/*
 * load_irep: the RITE bytecode reader that `picoruby -b file.mrb` uses
 * (mruby src/load.c), LOAD ONLY. mruby treats executing untrusted bytecode
 * as unsupported, so the irep is read, validated and freed but never run.
 * AFL file-input target: load_irep <file.mrb>
 */
#include <stdio.h>
#include <stdlib.h>
#include <mruby.h>
#include <mruby/irep.h>

/* Exported (MRB_API) by mruby src/load.c but not declared in a public header;
 * picoruby.c declares the loader it uses the same way. */
MRB_API mrb_irep *mrb_read_irep_buf(mrb_state *mrb, const void *buf, size_t bufsize);

int
main(int argc, char **argv)
{
  if (argc != 2) {
    fprintf(stderr, "usage: %s <file.mrb>\n", argv[0]);
    return 2;
  }
  FILE *fp = fopen(argv[1], "rb");
  if (!fp) { perror(argv[1]); return 2; }
  size_t cap = 4096, len = 0;
  unsigned char *buf = malloc(cap);
  size_t n;
  while (buf && (n = fread(buf + len, 1, cap - len, fp)) > 0) {
    len += n;
    if (len == cap) {
      unsigned char *nb = realloc(buf, cap *= 2);
      if (!nb) { free(buf); buf = NULL; }
      else buf = nb;
    }
  }
  fclose(fp);
  if (!buf) return 2;

  /* An exact-size copy, so ASan flags any read past the input. */
  unsigned char *data = malloc(len ? len : 1);
  if (!data) return 2;
  for (size_t i = 0; i < len; i++) data[i] = buf[i];
  free(buf);

  mrb_state *mrb = mrb_open();
  if (!mrb) { free(data); return 2; }
  mrb_irep *irep = mrb_read_irep_buf(mrb, data, len);
  if (irep) mrb_irep_decref(mrb, irep);
  mrb_close(mrb);
  free(data);
  return irep ? 0 : 1;
}

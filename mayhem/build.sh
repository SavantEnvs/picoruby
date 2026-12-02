#!/usr/bin/env bash
#
# mayhem/build.sh — build picoruby's fuzz targets and the oracle build test.sh runs.
#
# picoruby builds with mruby's rake build (ruby + rake are in the image; no network
# is needed — every gem in these configs is in-tree or a git submodule).
#   build/fuzz/bin/{picoruby,mrbc}   afl-clang-fast + ASan/UBSan (halting) + DWARF-3:
#                                    the Mayhem targets (AFL file-input, afl: true)
#   build/mayhem/load_irep           mayhem/harnesses/load_irep.c on the same libmruby.a
#   build/oracle/bin/{picoruby,mrbc} plain clang, project's normal flags: mayhem/test.sh
# rake is incremental, so a re-run on a built tree only relinks what changed.
set -euo pipefail
[ -n "${SOURCE_DATE_EPOCH:-}" ] || unset SOURCE_DATE_EPOCH

: "${SANITIZER_FLAGS=-fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer}"
: "${DEBUG_FLAGS:=-g -gdwarf-3}"
: "${CC:=clang}" ; : "${CXX:=clang++}"
: "${MAYHEM_JOBS:=$(nproc)}"
: "${COVERAGE_FLAGS=}"
: "${SRC:=/mayhem}"
export SANITIZER_FLAGS DEBUG_FLAGS CC CXX MAYHEM_JOBS COVERAGE_FLAGS

cd "$SRC"
mkdir -p build

# LeakSanitizer off for every fuzz binary (ASan + UBSan stay on).
LSAN_OFF_O=
if [ -n "$SANITIZER_FLAGS" ]; then
  "$CC" $SANITIZER_FLAGS $DEBUG_FLAGS -c mayhem/lsan_off.c -o build/lsan_off.o
  LSAN_OFF_O="$SRC/build/lsan_off.o"
fi

# 1) Fuzz build: the whole project (VM, compiler, every gem) instrumented for AFL.
#    afl-clang-fast (not a bare clang) because the targets are file-input CLI tools.
FUZZ_CC=afl-clang-fast \
FUZZ_CFLAGS="$SANITIZER_FLAGS $DEBUG_FLAGS" \
FUZZ_LDFLAGS="$SANITIZER_FLAGS $LSAN_OFF_O" \
AFL_QUIET=1 \
MRUBY_CONFIG="$SRC/mayhem/build_config/fuzz.rb" rake -j"$MAYHEM_JOBS"

# 1b) load_irep: the RITE bytecode reader (mruby src/load.c) on its own, load-only, linked
#     against the instrumented libmruby.a. The defines are the ones fuzz.rb and conf.picoruby set,
#     so the harness sees the same mrb_state the library was built with.
PICORB_DEFINES="-DPICORB_PLATFORM_POSIX -DMRB_TICK_UNIT=4 -DMRB_TIMESLICE_TICK_COUNT=3 -DMRB_INT64
  -DMRB_NO_BOXING -DMRB_UTF8_STRING -DPICORB_VM_MRUBY -DMRB_USE_TASK_SCHEDULER -DNDEBUG=1"
mkdir -p build/mayhem
AFL_QUIET=1 afl-clang-fast $SANITIZER_FLAGS $DEBUG_FLAGS $PICORB_DEFINES \
  -Ibuild/fuzz/include -Imrbgems/picoruby-mruby/lib/mruby/include -Imrbgems/picoruby-mruby/include \
  mayhem/harnesses/load_irep.c $LSAN_OFF_O build/fuzz/lib/libmruby.a -lssl -lcrypto -lm \
  -o build/mayhem/load_irep

# 2) Oracle build for test.sh: normal flags, no sanitizers.
FUZZ_CC="$CC" \
FUZZ_CFLAGS="-O2 $COVERAGE_FLAGS" \
FUZZ_LDFLAGS="$COVERAGE_FLAGS" \
MRUBY_CONFIG="$SRC/mayhem/build_config/oracle.rb" rake -j"$MAYHEM_JOBS"

ls -l build/fuzz/bin/picoruby build/fuzz/bin/mrbc build/mayhem/load_irep build/oracle/bin/picoruby build/oracle/bin/mrbc

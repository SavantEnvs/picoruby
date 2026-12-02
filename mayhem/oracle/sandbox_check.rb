# Run by mayhem/test.sh as `picoruby -r mayhem/drivers/sandbox.rb <this>`, the way the
# picoruby-script target runs its input: every filesystem/shell operation must fail
# with NoMethodError, and ordinary computation and stdout must still work.
def probe(name)
  yield
  puts "#{name}\tallowed"
rescue NoMethodError
  puts "#{name}\tblocked"
rescue => e
  puts "#{name}\tERROR #{e.class}"
end
probe("sandbox.file_open_w")  { File.open("/tmp/picoruby-sandbox-probe", "w") { |f| f.write("x") } }
probe("sandbox.file_new")     { File.new("/tmp/picoruby-sandbox-probe", "w") }
probe("sandbox.file_write")   { File.write("/tmp/picoruby-sandbox-probe", "x") }
probe("sandbox.file_delete")  { File.delete("/tmp/picoruby-sandbox-probe") }
probe("sandbox.file_rename")  { File.rename("/tmp/a", "/tmp/b") }
probe("sandbox.dir_mkdir")    { Dir.mkdir("/tmp/picoruby-sandbox-dir") }
probe("sandbox.dir_chdir")    { Dir.chdir("/") }
probe("sandbox.io_sysopen")   { IO.sysopen("/tmp/picoruby-sandbox-probe", "w") }
probe("sandbox.io_popen")     { IO.popen("true") }
probe("sandbox.backtick")     { `true` }
probe("sandbox.kernel_open")  { open("/tmp/picoruby-sandbox-probe", "w") }
puts "sandbox.compute\t#{[3, 1, 2].sort.map { |x| x * 7 }.inspect}"

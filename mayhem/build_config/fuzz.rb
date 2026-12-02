# Mayhem fuzz build: the host POSIX picoruby (mruby VM) with every gem the
# host gemboxes carry, compiled by afl-clang-fast with ASan+UBSan (halting)
# and DWARF-3 debug info. Flags come from mayhem/build.sh via the environment.
MRuby::Build.new('fuzz') do |conf|
  conf.toolchain :clang
  conf.cc.command = ENV.fetch('FUZZ_CC', 'clang')
  conf.linker.command = ENV.fetch('FUZZ_CC', 'clang')
  conf.cc.defines << "PICORB_PLATFORM_POSIX"
  conf.cc.defines << "MRB_TICK_UNIT=4"
  conf.cc.defines << "MRB_TIMESLICE_TICK_COUNT=3"
  conf.cc.defines << "MRB_INT64"
  conf.cc.defines << "MRB_NO_BOXING"
  conf.cc.defines << "MRB_UTF8_STRING"
  # libc malloc instead of the estalloc pool, so ASan sees every allocation
  conf.picoruby(alloc_estalloc: false)

  # conf.picoruby's release flags strip the link (-s) and omit frame pointers
  # for any compiler not named "clang"; keep symbols, debug info and frame
  # pointers, then add mayhem/build.sh's flags last so they win.
  conf.linker.flags.flatten!
  conf.linker.flags.reject! { |f| f == '-s' }
  conf.cc.flags.flatten!
  conf.cc.flags.reject! { |f| f == '-fomit-frame-pointer' }
  ENV.fetch('FUZZ_CFLAGS', '').split.each { |f| conf.cc.flags << f }
  ENV.fetch('FUZZ_LDFLAGS', '').split.each { |f| conf.linker.flags << f }

  conf.linker.libraries << 'ssl'
  conf.linker.libraries << 'crypto'

  conf.gembox "mruby-posix"
  conf.gembox "minimum"
  conf.gembox "core"
  conf.gembox "stdlib"
  conf.gem core: 'picoruby-bin-picoruby'
  # Net::HTTPResponse.parse (the HTTP response parser; the net-http target)
  conf.gem core: 'picoruby-net-http'
  # UART binding (argument handling, 894d88bff4); the POSIX port is stubs,
  # reached from Ruby through the picoruby-script target
  conf.gem core: 'picoruby-uart'
end

# Loaded with `picoruby -r` before every picoruby-script input, so the input
# (arbitrary Ruby) cannot change the filesystem and leave state behind for the
# next input. Every filesystem write, delete, rename, chmod, mkdir, chdir,
# chroot, pipe or shell command on the host build goes through the IO, File,
# Dir and FileTest classes or Kernel#`/open (mruby-io, mruby-dir,
# picoruby-posix-io, picoruby-dir, picoruby-vfs), so this removes all of
# them: every singleton method of those classes and their #initialize (so no
# new IO/File/Dir can be made). The already-open STDIN/STDOUT/STDERR keep
# their instance methods. An undefined method cannot be brought back from Ruby.
# Classes and libraries the input uses to compute stay untouched.
[:IO, :File, :Dir, :FileTest, :VFS].each do |name|
  next unless Object.const_defined?(name)
  k = Object.const_get(name)
  sc = k.singleton_class
  sc.instance_methods(false).each { |m| sc.send(:undef_method, m) }
  sc.private_instance_methods(false).each { |m| sc.send(:undef_method, m) }
  if k.is_a?(Class)
    k.send(:undef_method, :initialize) if k.private_method_defined?(:initialize) || k.method_defined?(:initialize)
  end
end
[:`, :open, :system, :exec, :spawn].each do |m|
  if Kernel.private_method_defined?(m) || Kernel.method_defined?(m)
    Kernel.send(:undef_method, m)
  end
  ks = Kernel.singleton_class
  if ks.private_method_defined?(m) || ks.method_defined?(m)
    ks.send(:undef_method, m)
  end
end

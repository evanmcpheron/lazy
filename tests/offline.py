"""Execute a Linux test and its children with IPv4/IPv6 sockets denied."""
import ctypes as c
import errno
import os
import socket
import sys


class Comparison(c.Structure):
    _fields_ = [("arg", c.c_uint), ("op", c.c_uint), ("value", c.c_uint64), ("other", c.c_uint64)]


def restrict_network():
    lib = c.CDLL("libseccomp.so.2")
    lib.seccomp_init.restype = c.c_void_p
    lib.seccomp_syscall_resolve_name.argtypes = [c.c_char_p]
    lib.seccomp_rule_add_array.argtypes = [c.c_void_p, c.c_uint32, c.c_int, c.c_uint, c.POINTER(Comparison)]
    lib.seccomp_load.argtypes = [c.c_void_p]
    lib.seccomp_release.argtypes = [c.c_void_p]
    ctx = lib.seccomp_init(0x7FFF0000)  # SCMP_ACT_ALLOW
    if not ctx:
        raise MemoryError("seccomp_init")
    try:
        for family in (socket.AF_INET, socket.AF_INET6):
            equal = Comparison(0, 4, family, 0)  # SCMP_CMP_EQ
            rc = lib.seccomp_rule_add_array(ctx, 0x50000 | errno.EACCES,
                                            lib.seccomp_syscall_resolve_name(b"socket"), 1, c.byref(equal))
            if rc != 0:
                raise OSError(-rc, "seccomp_rule_add_array")
        rc = lib.seccomp_load(ctx)
        if rc != 0:
            raise OSError(-rc, "seccomp_load")
    finally:
        lib.seccomp_release(ctx)


if __name__ == "__main__":
    restrict_network()
    os.execvp(sys.argv[1], sys.argv[1:])

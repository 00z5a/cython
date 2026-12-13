# mode: error
# tag: cpp

cdef extern from *:
    T tmpl[T](T a, T b)
    T varargs[T](T a, ...)

    # The overloads differ in the number of arguments.
    T overloaded[T](T a)
    T overloaded[T](T a, T b)

    cppclass Cls:
        T method[T](T a, T b)
        @staticmethod
        T static_method[T](T a, T b)

ctypedef int (*binop)(int, int)

cdef binop get_binop():
    return NULL

cdef wrong_count(Cls obj, binop f, bint flag):
    cdef binop[2] table
    tmpl[int](1, 2, 3)
    tmpl[int](1)
    varargs[int]()
    overloaded[int](1, 2, 3)
    obj.method[int](1, 2, 3)
    Cls.static_method[int](1)
    table[0](1, 2, 3)
    get_binop()(1)
    (<binop>f)(1, 2, 3)
    (f if flag else table[0])(1)

cdef right_count(Cls obj, binop f, bint flag):
    cdef binop[2] table
    tmpl[int](1, 2)
    varargs[int](1)
    varargs[int](1, 2, 3)
    overloaded[int](1)
    overloaded[int](1, 2)
    obj.method[int](1, 2)
    Cls.static_method[int](1, 2)
    table[0](1, 2)
    get_binop()(1, 2)
    (<binop>f)(1, 2)
    (f if flag else table[0])(1, 2)


_ERRORS = u"""
24:13: Call with wrong number of arguments (expected 2, got 3)
25:13: Call with wrong number of arguments (expected 2, got 1)
26:16: Call with wrong number of arguments (expected at least 1, got 0)
27:19: no suitable method found (candidates: 2)
28:19: Call with wrong number of arguments (expected 2, got 3)
29:26: Call with wrong number of arguments (expected 2, got 1)
30:12: Call with wrong number of arguments (expected 2, got 3)
31:15: Call with wrong number of arguments (expected 2, got 1)
32:14: Call with wrong number of arguments (expected 2, got 3)
33:29: Call with wrong number of arguments (expected 2, got 1)
"""

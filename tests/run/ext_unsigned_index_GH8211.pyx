# mode: run
# tag: subscript
# ticket: 8211

cimport cython
from libc.stdint cimport uint64_t


def raises_overflow(func, *args):
    try:
        func(*args)
    except OverflowError:
        return True
    return False


def raises_type_error(func, *args):
    try:
        func(*args)
    except TypeError:
        return True
    return False


class Index:
    def __index__(self):
        return 5


cdef class UnsignedKey:
    """
    >>> import sys
    >>> big = 2 * sys.maxsize + 1  # SIZE_MAX
    >>> m = UnsignedKey()
    >>> m[big] == big
    True
    >>> m[big] = 1
    >>> m.last == ('set', big)
    True
    >>> del m[big]
    >>> m.last == ('del', big)
    True
    >>> raises_overflow(m.__getitem__, -1), raises_overflow(lambda: m[-1])
    (True, True)
    >>> raises_overflow(m.__setitem__, -1, 1)
    True
    >>> raises_overflow(m.__delitem__, -1)
    True

    Only objects with "__index__" are valid keys, as for the sequence protocol.

    >>> m[Index()]
    5
    >>> m[Index()] = 1
    >>> m.last
    ('set', 5)
    >>> raises_type_error(lambda: m[1.5]), raises_type_error(m.__getitem__, 1.5)
    (True, True)
    >>> raises_type_error(m.__setitem__, 1.5, 1), raises_type_error(m.__delitem__, 1.5)
    (True, True)
    >>> raises_type_error(lambda: m[bytearray(b'3')])
    True
    """
    cdef public object last

    def __getitem__(self, size_t key):
        return key

    def __setitem__(self, size_t key, value):
        self.last = ('set', key)

    def __delitem__(self, size_t key):
        self.last = ('del', key)


cdef class UInt64Key:
    """
    >>> UInt64Key()[2**64 - 1] == 2**64 - 1
    True
    """
    def __getitem__(self, uint64_t key):
        return key


cdef class UnsignedCharKey:
    """
    >>> m = UnsignedCharKey()
    >>> m[255]
    255
    >>> raises_overflow(lambda: m[256]), raises_overflow(lambda: m[-1])
    (True, True)
    """
    def __getitem__(self, unsigned char key):
        return key


cdef class LongLongKey:
    """
    >>> LongLongKey()[2**63 - 1] == 2**63 - 1
    True
    >>> LongLongKey()[-1]
    -1
    >>> LongLongKey()[Index()]
    5
    >>> raises_type_error(lambda: LongLongKey()[1.5])
    True
    """
    def __getitem__(self, long long key):
        return key


@cython.collection_type("sequence")
cdef class DeclaredSequence:
    """
    A declared sequence keeps counting negative indices from the end.

    >>> s = DeclaredSequence()
    >>> s[1], s[-1]
    (10, 20)
    >>> list(s)
    [0, 10, 20]
    """
    def __len__(self):
        return 3

    def __getitem__(self, size_t index):
        if index >= 3:
            raise IndexError(index)
        return index * 10

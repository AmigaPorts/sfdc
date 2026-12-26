#include <proto/nobase.h>

WORD read_mask(struct Library *resource)
{
    return ReadMask(resource, 1);
}

#if defined(__USE_INLINE__) && !defined(_NO_INLINE)
#include <proto/os4.h>
#include <clib/os4_protos.h>

/* GetCallback takes an implicit Self, but its result does not. */
int call_callback(void)
{
    return GetCallback(37)(5, 6);
}
#endif

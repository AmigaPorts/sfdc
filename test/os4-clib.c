#include <clib/os4_protos.h>

/* Both arguments must go on the stack, including the first one. */
void call_send(int first, int second)
{
    Send(first, second);
}

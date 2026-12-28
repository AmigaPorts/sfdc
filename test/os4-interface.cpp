#include <exec/interfaces.h>

/* Check the actual arguments to Exec without needing a running AmigaOS. */
#ifdef EXPECT_NAMED
#define EXPECT_NAME "controller"
#define EXPECT_VERSION 7
#else
#define EXPECT_NAME "main"
#define EXPECT_VERSION 1
#endif

#define GetInterface(base, name, version, tags) \
    [] { \
        static_assert(__builtin_strcmp(name, EXPECT_NAME) == 0, "interface name"); \
        static_assert(version == EXPECT_VERSION, "interface version"); \
        return nullptr; \
    }()
#define DropInterface(iface) ((void)(iface))

#include <interface.h>

void check_interface(struct Library *base)
{
    Os4IFace::DestroyIFace(Os4IFace::CreateIFace(base));
}

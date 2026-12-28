# Smoke test: generate the header flavours the m68k-amigaos toolchain
# asks sfdc for and check that the expected symbols come out.
#
#   make -C test [SFDC=../sfdc] [CC=m68k-amigaos-gcc]

SFDC ?= ../sfdc
FD2SFD ?= $(dir $(SFDC))fd2sfd
FD2PRAGMA ?= $(dir $(SFDC))fd2pragma
SFD = test_lib.sfd
OUT = out

# The generated code is compiled with an Amiga compiler (check-compile)
ifeq ($(origin CC),default)
CC = m68k-amigaos-gcc
endif

all: check check-os4 check-headername check-fd check-compile

# The library bases for libnix's startup code to open, one per kind of name
AUTOOPEN_SFD = $(SFD) $(wildcard autoopen/*_lib.sfd)
base = '^void\* $(1)\[2\] = { (void\*)-1, "$(2)" };'

# What goes into a link library besides the bases
LIB = $(OUT)/stubs/.done $(OUT)/lvolib.s

# The headers a program includes, laid out as in an include directory
TEST_INCLUDES = \
	$(OUT)/include/proto/test.h \
	$(OUT)/include/inline/test.h \
	$(OUT)/include/clib/test_protos.h

check: $(OUT)/inline.h $(OUT)/inline_vbcc.h $(OUT)/proto.h $(OUT)/lvo.i $(OUT)/clib.h check-autoopen $(LIB)
	grep -q '^#define TestAdd(___a, ___b)' $(OUT)/inline.h
	grep -q '^#define TestLookup(___list, ___name)' $(OUT)/inline.h
	grep -q '^#define TestPrintf(' $(OUT)/inline.h
	grep -qF 'register VOID (**__v1)() __asm("a1")' $(OUT)/inline.h
	# a 64-bit result takes d1 too, so d1 is no other output
	sed -n '/define __TestSqrt_base/,/^$$/p' $(OUT)/inline.h | grep -q ': "=d"(__v_ret).$$'
	sed -n '/define __TestRatio_base/,/^$$/p' $(OUT)/inline.h | grep -q ': "=d"(__v_ret).$$'
	sed -n '/define __TestFix_base/,/^$$/p' $(OUT)/inline.h | grep -q ': "=d"(__v_ret), "=d"(__v_d1).$$'
	grep -q '^#define TestAdd(a, b) __TestAdd(TestBase, (a), (b))' $(OUT)/inline_vbcc.h
	# vbcc: the variable arguments' address in the register of the "...",
	# or of the last named argument when the array starts with it
	grep -qF 'LONG __TestPrintf(__reg("a6") struct Library * , __reg("a0") CONST_STRPTR format , ... ) = "\tlea\t0(a7),a1\n\tjsr\t-42(a6)";' $(OUT)/inline_vbcc.h
	grep -qF 'LONG __TestFPrintf(__reg("a6") struct Library * , __reg("d1") LONG fh , __reg("d2") CONST_STRPTR format , ... ) = "\tmove.l\td3,-(a7)\n\tmove.l\ta7,d3\n\taddq.l\t#4,d3\n\tjsr\t-66(a6)\n\tmove.l\t(a7)+,d3";' $(OUT)/inline_vbcc.h
	grep -qF 'APTR __TestNewObject(__reg("a6") struct Library * , __reg("a0") CONST_STRPTR cl , Tag tag1 , ... ) = "\tmove.l\ta2,-(a7)\n\tlea\t4(a7),a2\n\tjsr\t-72(a6)\n\tmove.l\t(a7)+,a2";' $(OUT)/inline_vbcc.h
	grep -qF 'LONG __TestDPrintf(__reg("a6") struct Library * , __reg("a0") CONST_STRPTR format , ... ) = "\tmove.l\ta7,d1\n\tjsr\t-78(a6)";' $(OUT)/inline_vbcc.h
	grep -q 'TestBase' $(OUT)/proto.h
	grep -q '^#  include <inline/test_protos.h>' $(OUT)/proto.h
	grep -q '_LVOTestAdd' $(OUT)/lvo.i
	! grep -q '_LVOTestPrivate' $(OUT)/lvo.i
	grep -q 'LONG TestAdd(' $(OUT)/clib.h
	grep -q '^  return __TestAdd_base(BASE_NAME, ___a, ___b);' $(OUT)/stubs/TestAdd.c
	grep -q '^  __TestReset_base(BASE_NAME);' $(OUT)/stubs/TestReset.c
	grep -q '^#define __TestPrintfA_base(' $(OUT)/stubs/TestPrintf.c
	grep -q '^  return __TestPrintfA_base(BASE_NAME, ___format, (APTR) (&___format + 1));' $(OUT)/stubs/TestPrintf.c
	test ! -e $(OUT)/stubs/TestPrivate.c
	grep -q '^_LVOTestAdd = -30' $(OUT)/lvolib.s
	grep -q '^_LVOTestPrivate = -54' $(OUT)/lvolib.s
	@echo "sfdc smoke test passed"

# --headername: the proto and inline headers include each other under the
# caller's name, and clib/ keeps the base name
check-headername: $(OUT)/headername/proto.h $(OUT)/headername/inline.h
	grep -q '^#   include <inline/test_lib.h>' $(OUT)/headername/proto.h
	grep -q '^#  include <inline/test_lib_protos.h>' $(OUT)/headername/proto.h
	grep -q '^#include <clib/test_protos.h>' $(OUT)/headername/proto.h
	grep -q '^#include <proto/test_lib.h>' $(OUT)/headername/inline.h
	@echo "sfdc headername test passed"

$(OUT)/headername/proto.h: MODE = proto
$(OUT)/headername/inline.h: MODE = macros

$(OUT)/headername/proto.h $(OUT)/headername/inline.h: $(SFD) $(SFDC)
	mkdir -p $(dir $@)
	$(SFDC) --target=m68k-gcc-amigaos --mode=$(MODE) --headername=test_lib --output=$@ $<

# With a cross compiler, what goes into a link library also compiles:
#   make -C test check-compile CC=m68k-amigaos-gcc
check-compile: $(LIB) $(OUT)/autoopen/.done $(TEST_INCLUDES)
	for f in $(OUT)/stubs/*.c $(OUT)/autoopen/test.c $(OUT)/lvolib.s; do \
	  $(CC) -Os -Wall -Werror -D__libnix__ -c $$f -o $(OUT)/compile.o || exit 1; \
	done
	$(CC) -Os -Wall -Wextra -Werror -I$(OUT)/include -c include.c -o $(OUT)/compile.o
	$(CC) -Os -Wall -Wextra -Werror -I$(OUT)/include -c call.c -o $(OUT)/compile.o
	$(CC) -O0 -I$(OUT)/include -S include.c -o $(OUT)/include.s
	! grep -q '_va:' $(OUT)/include.s
	@echo "sfdc compile test passed"

# FD input: fd/sample_lib.fd and fd/sample_protos.h have a case of each
# rule of the conversion, fd/bad_lib.fd and fd/bad_protos.h its errors
check-fd: $(FD2SFD) $(FD2PRAGMA) $(OUT)/fd/test_lib.fd $(OUT)/fd/test_protos.h
	$(FD2SFD) fd/sample_lib.fd fd/sample_protos.h -o $(OUT)/fd/sample_lib.sfd 2>$(OUT)/fd/sample.err
	cmp fd/sample_lib.sfd $(OUT)/fd/sample_lib.sfd
	cmp fd/sample.err $(OUT)/fd/sample.err
	! $(FD2SFD) fd/bad_lib.fd fd/bad_protos.h -o $(OUT)/fd/bad_lib.sfd 2>$(OUT)/fd/bad.err
	cmp fd/bad.err $(OUT)/fd/bad.err
	test ! -e $(OUT)/fd/bad_lib.sfd
	# The FD and clib files written from an SFD file convert back to it
	$(FD2SFD) $(OUT)/fd/test_lib.fd $(OUT)/fd/test_protos.h -o $(OUT)/fd/test_lib.sfd
	$(SFDC) --quiet --target=m68k-gcc-amigaos --mode=macros $(SFD) >$(OUT)/fd/test-from-sfd.h
	$(SFDC) --quiet --target=m68k-gcc-amigaos --mode=macros $(OUT)/fd/test_lib.sfd | cmp $(OUT)/fd/test-from-sfd.h -
	# fd2pragma: both of its command lines, and its file names
	$(FD2PRAGMA) fd/sample_lib.fd CLIB fd/sample_protos.h TO $(OUT)/fd SPECIAL 40 2>/dev/null | grep -qx 'ResultFile: $(OUT)/fd/sample.h'
	$(SFDC) --quiet --target=m68k-gcc-amigaos --mode=macros $(OUT)/fd/sample_lib.sfd | cmp $(OUT)/fd/sample.h -
	$(FD2PRAGMA) -i fd/sample -s 21 -t $(OUT)/fd 2>/dev/null | grep -qx 'ResultFile: $(OUT)/fd/sample_lib.i'
	! $(FD2PRAGMA) -i fd/sample_lib.fd -s 40 -t $(OUT)/fd >/dev/null 2>&1
	! $(FD2PRAGMA) -i fd/sample_lib.fd -s 12 -t $(OUT)/fd >/dev/null 2>&1
	@echo "sfdc FD test passed"

$(OUT)/fd/test_lib.fd: MODE = fd
$(OUT)/fd/test_protos.h: MODE = clib

$(OUT)/fd/test_lib.fd $(OUT)/fd/test_protos.h: $(SFD) $(SFDC)
	mkdir -p $(dir $@)
	$(SFDC) --quiet --mode=$(MODE) --output=$@ $<

# One run for all the SFD files, which must not warn.  A gadget, image or
# datatype class gets its directory; exec.library, a device and an SFD file
# without ==libname get no entry.
check-autoopen: $(OUT)/autoopen/.done
	test ! -s $(OUT)/autoopen/.done
	grep -q $(call base,TestBase,test.library) $(OUT)/autoopen/test.c
	grep -q $(call base,MiscBase,misc.resource) $(OUT)/autoopen/misc.c
	grep -q $(call base,ButtonBase,gadgets/button.gadget) $(OUT)/autoopen/button.c
	grep -q $(call base,BevelBase,images/bevel.image) $(OUT)/autoopen/bevel.c
	grep -q $(call base,PictureBase,datatypes/picture.datatype) $(OUT)/autoopen/picture.c
	! grep -q LIB_LIST $(OUT)/autoopen/timer.c
	! grep -q LIB_LIST $(OUT)/autoopen/exec.c
	! grep -q LIB_LIST $(OUT)/autoopen/engine.c

$(OUT):
	mkdir -p $(OUT)

$(OUT)/autoopen/.done: $(AUTOOPEN_SFD) $(SFDC) | $(OUT)
	rm -rf $(OUT)/autoopen && mkdir -p $(OUT)/autoopen
	$(SFDC) --quiet --target=m68k-amigaos --mode=autoopen --output=$(OUT)/autoopen/%n.c $(AUTOOPEN_SFD) 2>$@.err
	mv $@.err $@

$(OUT)/stubs/.done: $(SFD) $(SFDC) | $(OUT)
	rm -rf $(OUT)/stubs && mkdir -p $(OUT)/stubs
	$(SFDC) --target=m68k-gcc-amigaos --mode=stubs --output=$(OUT)/stubs/%f.c $<
	touch $@

$(OUT)/lvolib.s: $(SFD) $(SFDC) | $(OUT)
	$(SFDC) --target=m68k-gcc-amigaos --mode=lvolib --output=$@ $<

$(OUT)/inline.h: $(SFD) $(SFDC) | $(OUT)
	$(SFDC) --target=m68k-gcc-amigaos --mode=macros --output=$@ $<

$(OUT)/include/proto/test.h: MODE = proto
$(OUT)/include/inline/test.h: MODE = macros
$(OUT)/include/clib/test_protos.h: MODE = clib

$(TEST_INCLUDES): $(SFD) $(SFDC)
	mkdir -p $(dir $@)
	$(SFDC) --target=m68k-gcc-amigaos --mode=$(MODE) --output=$@ $<

$(OUT)/inline_vbcc.h: $(SFD) $(SFDC) | $(OUT)
	$(SFDC) --target=m68kvbcc-amigaos --mode=macros --output=$@ $<

$(OUT)/proto.h: $(SFD) $(SFDC) | $(OUT)
	$(SFDC) --target=m68k-amigaos --mode=proto --output=$@ $<

$(OUT)/lvo.i: $(SFD) $(SFDC) | $(OUT)
	$(SFDC) --target=m68k-amigaos --mode=lvo --output=$@ $<

$(OUT)/clib.h: $(SFD) $(SFDC) | $(OUT)
	$(SFDC) --target=m68k-amigaos --mode=clib --output=$@ $<

clean:
	rm -rf $(OUT)

.PHONY: all check check-autoopen check-compile check-fd check-headername clean

# AmigaOS 4 keeps private and reserved slots and has a separate method
# for each varargs entry.  No cross compiler is needed for these checks.
.PHONY: check-os4
check-os4: os4_lib.sfd nobase_lib.sfd $(SFDC)
	mkdir -p $(OUT)/os4
	for mode in interface macros proto clib; do \
	  $(SFDC) --quiet --target=ppc-amigaos --mode=$$mode $< >$(OUT)/os4/$$mode.h || exit 1; \
	done
	grep -Fq '#if defined(OS4_INTERFACE) && defined(OS4_VERSION)' $(OUT)/os4/interface.h
	grep -Fq 'GetInterface((struct Library*) _Os4Base, OS4_INTERFACE, OS4_VERSION, NULL)' $(OUT)/os4/interface.h
	grep -Fq 'GetInterface((struct Library*) _Os4Base, "main", 1, NULL)' $(OUT)/os4/interface.h
	grep -Fq 'int APICALL (*(*GetCallback)(struct Os4IFace *Self, int index))(int, int);' $(OUT)/os4/interface.h
	grep -Fq 'int (*GetCallback(int index))(int, int);' $(OUT)/os4/clib.h
	grep -Fq 'void APICALL (*SetAttrs)(struct Os4IFace *Self, ...);' $(OUT)/os4/interface.h
	grep -Fq '(*LogV)(struct Os4IFace *Self, CONST_STRPTR fmt, long * args);' $(OUT)/os4/interface.h
	grep -Fq 'void LogV(CONST_STRPTR fmt, va_list args);' $(OUT)/os4/clib.h
	grep -Fq 'void Log(CONST_STRPTR fmt, ...)' $(OUT)/os4/clib.h
	grep -Fq 'void Send(...) __attribute__((linearvarargs));' $(OUT)/os4/clib.h
	grep -Fq 'void APICALL (*Send)(struct Os4IFace *Self, ...);' $(OUT)/os4/interface.h
	grep -Fq 'IOs4->Send(__VA_ARGS__)' $(OUT)/os4/macros.h
	grep -Fq '#define SetAttrs(...)' $(OUT)/os4/macros.h
	grep -Fq 'IOs4->SetAttrs(__VA_ARGS__)' $(OUT)/os4/macros.h
	grep -Fq 'define CLIB_OS4_PROTOS_H 1' $(OUT)/os4/proto.h
	grep -Fq 'include <inline4/os4.h>' $(OUT)/os4/proto.h
	grep -Fq 'include <ppcinline/os4.h>' $(OUT)/os4/proto.h
	grep -Eo 'Pad[0-9]+|Setup|GetCallback|SetAttrsA|PrintA' $(OUT)/os4/interface.h | \
	  paste -sd ' ' - | grep -Fxq 'Pad1 Setup GetCallback Pad2 Pad3 SetAttrsA PrintA Pad4'
	$(SFDC) --quiet --target=ppc-amigaos --mode=proto nobase_lib.sfd >$(OUT)/os4/nobase.h
	grep -Fq '#include <clib/nobase_protos.h>' $(OUT)/os4/nobase.h
	! grep -Eq 'CLIB_NOBASE_PROTOS_H|inline4/|interfaces/' $(OUT)/os4/nobase.h

# With AmigaOS 4 GCC and its SDK: make -C test check-os4-compile
OS4_CC ?= ppc-amigaos-gcc
OS4_CFLAGS = -Wall -Werror -pedantic-errors -O2 -I$(OUT)/os4

# A name or version on its own must leave the default lookup intact.
OS4_CHECK_CXX = $(OS4_CC) $(OS4_CFLAGS) -std=c++11 -fsyntax-only

.PHONY: check-os4-interface
check-os4-interface: check-os4
	$(OS4_CHECK_CXX) os4-interface.cpp
	$(OS4_CHECK_CXX) -DOS4_INTERFACE='"controller"' os4-interface.cpp
	$(OS4_CHECK_CXX) -DOS4_VERSION=7 os4-interface.cpp
	$(OS4_CHECK_CXX) -DOS4_INTERFACE='"controller"' -DOS4_VERSION=7 -DEXPECT_NAMED os4-interface.cpp

.PHONY: check-os4-compile
check-os4-compile: check-os4-interface
	cd $(OUT)/os4 && mkdir -p proto inline4 interfaces clib
	cd $(OUT)/os4 && cp proto.h proto/os4.h && cp nobase.h proto/nobase.h
	cd $(OUT)/os4 && cp macros.h inline4/os4.h && cp interface.h interfaces/os4.h
	cp $(OUT)/os4/clib.h $(OUT)/os4/clib/os4_protos.h
	$(SFDC) --quiet --target=ppc-amigaos --mode=clib nobase_lib.sfd >$(OUT)/os4/clib/nobase_protos.h
	$(OS4_CC) $(OS4_CFLAGS) -std=c11 -fsyntax-only os4.c
	$(OS4_CC) $(OS4_CFLAGS) -std=c11 -D_NO_INLINE -fsyntax-only os4.c
	$(OS4_CC) $(OS4_CFLAGS) -std=c11 -D__USE_INLINE__ -S os4.c -o $(OUT)/os4/callback.s
	grep -Eq 'li[[:space:]]+4,37$$' $(OUT)/os4/callback.s
	grep -Eq 'li[[:space:]]+3,5$$' $(OUT)/os4/callback.s
	grep -Eq 'li[[:space:]]+4,6$$' $(OUT)/os4/callback.s
	set -e; for std in c99 c11 c23; do \
	  $(OS4_CC) $(OS4_CFLAGS) -std=$$std -S os4-clib.c -o $(OUT)/os4/$$std.s; \
	  grep -Eq 'stw[[:space:]]+3,8\(1\)' $(OUT)/os4/$$std.s; \
	  grep -Eq 'stw[[:space:]]+4,12\(1\)' $(OUT)/os4/$$std.s; \
	done
	@echo "sfdc AmigaOS 4 compile test passed"

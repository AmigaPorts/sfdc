
### Class Proto: Create a proto file ##########################################

BEGIN {
    package Proto;

    sub new {
      my $proto    = shift;
      my %params   = @_;
      my $class    = ref($proto) || $proto;
      my $self     = {};
      $self->{SFD} = $params{'sfd'};
      bless ($self, $class);
      return $self;
    }

    sub header {
      my $self = shift;
      my $sfd  = $self->{SFD};

      my $base      = $$sfd{'base'};
      my $basename  = $$sfd{'basename'};
      my $BASENAME  = $$sfd{'BASENAME'};
      my $BaseName  = $$sfd{'BaseName'};
      my $basetype  = $$sfd{'basetype'};
      my $header    = $$sfd{'headername'};

      print "/* Automatically generated header (sfdc SFDC_VERSION)! Do not edit! */\n";
      print "\n";
      print "#ifndef PROTO_${BASENAME}_H\n";
      print "#define PROTO_${BASENAME}_H\n";
      print "\n";
      # Keep later clib declarations out of the inline4 macros.  Without
      # a base there is no interface, so clib is still the only API.
      if ($base ne '') {
          print "#ifdef __amigaos4__\n";
          print "# ifndef CLIB_${BASENAME}_PROTOS_H\n";
          print "#  define CLIB_${BASENAME}_PROTOS_H 1\n";
          print "# endif\n";
          print "#else\n";
      }
      print "#include <clib/${basename}_protos.h>\n";
      print "#endif\n" if $base ne '';
      print "\n";

      if ($base ne '') {
          print "#if defined(_CONST_BASES)\n";
		  print "# ifndef __CONSTLIBBASEDECL__\n";
          print "# define __CONSTLIBBASEDECL__ const\n";
          print "# endif /* __CONSTLIBBASEDECL__ */\n";
		  print "# ifndef __SEGMENTLIBBASEDECL__\n";
          print "# define __SEGMENTLIBBASEDECL__  __attribute__((__section__(\".data\")))\n";
          print "# endif /* __SEGMENTLIBBASEDECL__ */\n";
          print "#endif /* _CONST_BASES */\n";

          print "#ifdef __amigaos4__\n";
          # An SFD include may itself include this proto header.  Make
          # its types available before expanding interface or inline4.
          foreach my $inc (@{$sfd->{includes}}) {
              print "# include $inc\n";
          }
          print "# include <interfaces/${header}.h>\n";
          print "# ifndef __NOGLOBALIFACE__\n";
          print "   extern struct ${BaseName}IFace *I${BaseName};\n";
          print "# endif /* __NOGLOBALIFACE__*/\n";
          print "#endif /* __amigaos4__ */\n";
          print "#ifndef __NOLIBBASE__\n";
          print "  extern ${basetype}\n";
          print "# ifdef __CONSTLIBBASEDECL__\n";
          print "   __CONSTLIBBASEDECL__\n";
          print "# endif /* __CONSTLIBBASEDECL__ */\n";
          print "  ${base}\n";
		  print "# ifdef __SEGMENTLIBBASEDECL__\n";
          print " __SEGMENTLIBBASEDECL__\n";
          print "# endif /* __SEGMENTLIBBASEDECL__ */\n";          
          print ";\n";
          print "#endif /* !__NOLIBBASE__ */\n";
          print "\n";
      }

      if ($base ne '') {
          print "#ifndef _NO_INLINE\n";
          print "# if defined(__amigaos4__)\n";
          print "#  ifdef __USE_INLINE__\n";
          print "#   include <inline4/${header}.h>\n";
          print "#  endif\n";
          print "# elif defined(__GNUC__)\n";
      }
      else {
          print "#if !defined(_NO_INLINE) && !defined(__amigaos4__)\n";
          print "# if defined(__GNUC__)\n";
      }
      print "#  ifdef __AROS__\n";
      print "#   include <defines/${header}.h>\n";
      print "#  elif defined(__MORPHOS__)\n";
      print "#   include <ppcinline/${header}.h>\n";
      print "#  else\n";
      print "#   include <inline/${header}.h>\n";
      print "#  endif\n";
      print "# elif defined(__VBCC__)\n";
      print "#  include <inline/${header}_protos.h>\n";
      print "# else\n";
      print "#  include <pragmas/${basename}_pragmas.h>\n";
      print "# endif\n";
      print "#endif /* _NO_INLINE */\n";
      print "\n";
    }

    sub function {
      # Nothing to do here ...
    }

    sub footer {
      my $self = shift;
      my $sfd  = $self->{SFD};

      print "#endif /* !PROTO_$$sfd{'BASENAME'}_H */\n";
    }
}

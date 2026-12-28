
### Class Interface: Create a struct with function pointers ###################

BEGIN {
    package InterfaceAOS4;
    use vars qw(@ISA);
    @ISA = qw( Interface );

    sub new {
      my $proto  = shift;
      my $class  = ref($proto) || $proto;
      my $self   = $class->SUPER::new( @_ );
      bless ($self, $class);
      return $self;
    }

    # Helper functions
    sub define_interface_data {
      my $self     = shift;
      my $sfd      = $self->{SFD};

      print "#include <exec/interfaces.h>\n";
    }


    sub output_prelude {
      my $self     = shift;
      my $sfd      = $self->{SFD};

      print "  struct InterfaceData Data;\n";
      print "\n";
      print "#if defined(__cplusplus) && defined(GetInterface) && defined(DropInterface)\n";
      print "  static struct $sfd->{BaseName}IFace* CreateIFace($sfd->{basetype} _$sfd->{base}) {\n";
      print "#if defined($sfd->{BASENAME}_INTERFACE) && defined($sfd->{BASENAME}_VERSION)\n";
      print "    return (struct $sfd->{BaseName}IFace*) GetInterface((struct Library*) _$sfd->{base}, $sfd->{BASENAME}_INTERFACE, $sfd->{BASENAME}_VERSION, NULL);\n";
      print "#else\n";
      print "    return (struct $sfd->{BaseName}IFace*) GetInterface((struct Library*) _$sfd->{base}, \"main\", 1, NULL);\n";
      print "#endif\n";
      print "  }\n";
      print "\n";
      print "  static void DestroyIFace(struct $sfd->{BaseName}IFace* _iface) {\n";
      print "      DropInterface((struct Interface*) _iface);\n";
      print "  }\n";
      print "#endif\n";
      print "\n";
      print "  ULONG APICALL (*Obtain)(struct $sfd->{BaseName}IFace *Self);\n";
      print "  ULONG APICALL (*Release)(struct $sfd->{BaseName}IFace *Self);\n";
      print "  void APICALL (*Expunge)(struct $sfd->{BaseName}IFace *Self);\n";
      print "  struct Interface * APICALL (*Clone)(struct $sfd->{BaseName}IFace *Self);\n";
      $self->reserve ($sfd->{leading_reserve});
    }

    sub footer {
      my $self = shift;
      $self->reserve ($self->{SFD}->{trailing_reserve});
      $self->SUPER::footer ();
    }

    # The first tag or method argument belongs on the stack, with the
    # rest of the variable arguments.  Use the same list in inline4.
    sub arguments {
      my ($prototype, $field) = @_;
      my @args = @{$prototype->{$field}};
      if ($prototype->{type} eq 'varargs' &&
          ($prototype->{subtype} eq 'tagcall' ||
           $prototype->{subtype} eq 'methodcall')) {
          splice @args, -2, 1;
      }
      return @args;
    }

    sub output_function {
      my ($self, %params) = @_;
      my $prototype = $params{prototype};
      my $sfd = $self->{SFD};
      my @args = arguments ($prototype, 'args');
      # As in idltool, a va_list parameter in the interface is a pointer
      # to the linear argument list, not the C compiler's va_list.
      s/^va_list\s+/long * / for @args;
      my $args = join (', ', "struct $sfd->{BaseName}IFace *Self", @args);
      print "  ", main::rewrite_type_for_declaration (
          $prototype->{return}, "(*$prototype->{funcname})($args)", "APICALL"), ";\n";
    }
}

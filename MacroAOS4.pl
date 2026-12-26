
### Class MacroAOS4: Create a AOS4-style macro file ###########################

BEGIN {
    package MacroAOS4;
    use vars qw(@ISA);
    @ISA = qw( Macro );

    sub new {
      my $proto  = shift;
      my $class  = ref($proto) || $proto;
      my $self   = $class->SUPER::new( @_ );
      bless ($self, $class);
      return $self;
    }

    sub header {
      my $self = shift;
      my $sfd = $self->{SFD};
      print "/* Automatically generated header (sfdc SFDC_VERSION)! Do not edit! */\n\n";
      print "#ifndef INLINE4_$sfd->{BASENAME}_H\n";
      print "#define INLINE4_$sfd->{BASENAME}_H\n\n";
      print "#include <interfaces/$sfd->{headername}.h>\n\n";
    }

    sub footer {
      my $self = shift;
      print "#endif /* INLINE4_$self->{SFD}->{BASENAME}_H */\n";
    }

    sub function {
      my ($self, %params) = @_;
      my $prototype = $params{prototype};
      my @names = InterfaceAOS4::arguments ($prototype, '___argnames');
      $self->SUPER::function (prototype => {
          %$prototype, ___argnames => \@names, numargs => scalar @names
      });
    }

    sub function_start {
      my $self      = shift;
      my %params    = @_;
      my $prototype = $params{'prototype'};
      my $sfd       = $self->{SFD};

      if ($prototype->{type} eq 'function' ||
          $prototype->{type} eq 'varargs') {
          printf "      I$sfd->{BaseName}->$prototype->{funcname}(";
      }
      else {
          $self->SUPER::function_start (@_);
      }
    }

    sub function_arg {
      my $self      = shift;
      my %params    = @_;
      my $prototype = $params{'prototype'};
      my $argtype   = $params{'argtype'};
      my $argname   = $params{'argname'};
      my $argreg    = $params{'argreg'};
      my $argnum    = $params{'argnum'};
      my $sfd       = $self->{SFD};

      if ($prototype->{type} eq 'function' ||
          $prototype->{type} eq 'varargs') {
          if ($argname eq '...') {
            # A printf-style call can have no trailing arguments.
            print $argnum ? ", ##__VA_ARGS__" : "__VA_ARGS__";
          }
          else {
            print ", " unless $argnum == 0;
            print "($argname)";
          }
      }
      else {
          $self->SUPER::function_arg (@_);
      }
    }
    sub function_end {
      my $self      = shift;
      my %params    = @_;
      my $prototype = $params{'prototype'};
      my $sfd       = $self->{SFD};
      if ($prototype->{type} eq 'function' ||
          $prototype->{type} eq 'varargs') {
          print ")\n";
      }
      else {
          $self->SUPER::function_end (@_);
      }
    }
}

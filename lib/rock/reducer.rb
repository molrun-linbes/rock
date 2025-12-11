# frozen_string_literal: true

require_relative "structures"

module Rock
  # Implements Nock 4K.
  module Reducer
    extend self

    ZERO = A[0]
    ONE = A[1]
    TWO = A[2]
    THREE = A[3]
    FOUR = A[4]
    ZERO_ONE = C[ZERO, ONE]
    ZERO_THREE = C[ZERO, THREE]
    TWO_THREE = C[TWO, THREE]

    def reduce(op)
      case op
      in Wut[noun]
        wut(noun)
      in Lus[noun]
        lus(noun)
      in Tis[noun]
        tis(noun)
      in Fas[noun]
        fas(noun)
      in Hax[noun]
        hax(noun)
      in Tar[noun]
        tar(noun)
      else
        arg_error!(noun)
      end
    end

    private

    # ?[a b]              0
    # ?a                  1
    def wut(noun)
      case noun
      when C
        ZERO
      when A
        ONE
      else
        arg_error!(noun)
      end
    end

    # +[a b]              +[a b]
    # +a                  1 + a
    def lus(noun)
      case noun
      when C
        raise Bottom
      when A
        A[noun.one + 1]
      else
        arg_error!(noun)
      end
    end

    # =[a a]              0
    # =[a b]              1
    def tis(noun)
      case noun
      in C[a, ^a]
        ZERO
      in C
        ONE
      else
        arg_error!(noun)
      end
    end

    # /[1 a]              a
    # /[2 a b]            a
    # /[3 a b]            b
    # /[(a + a) b]        /[2 /[a b]]
    # /[(a + a + 1) b]    /[3 /[a b]]
    # /a                  /a
    def fas(noun)
      case noun
      in C[ONE, a]
        a
      in C[TWO, C[a, _]]
        a
      in C[THREE, C[_, b]]
        b
      in C[A[4.. => a], b]
        Fas[C[A[2 + a % 2], Fas[C[A[a / 2], b]]]]
      in A | C
        raise Bottom
      else
        arg_error!(noun)
      end
    end

    # #[1 a b]            a
    # #[(a + a) b c]      #[a [b /[(a + a + 1) c]] c]
    # #[(a + a + 1) b c]  #[a [/[(a + a) c] b] c]
    # #a                  #a
    def hax(noun)
      case noun
      in C[ONE, C[a, _]]
        a
      in C[A[2.. => a], C[b, c]]
        rep =
          if a.even?
            C[b, Fas[C[A[a + 1], c]]]
          else
            C[Fas[C[A[a - 1], c]], b]
          end
        Hax[C[A[a / 2], C[rep, c]]]
      in A | C
        raise Bottom
      else
        arg_error!(noun)
      end
    end

    # *[a [b c] d]        [*[a b c] *[a d]]
    # *[a 0 b]            /[b a]
    # *[a 1 b]            b
    # *[a 2 b c]          *[*[a b] *[a c]]
    # *[a 3 b]            ?*[a b]
    # *[a 4 b]            +*[a b]
    # *[a 5 b c]          =[*[a b] *[a c]]
    # *[a 6 b c d]        *[a *[[c d] 0 *[[2 3] 0 *[a 4 4 b]]]]
    # *[a 7 b c]          *[*[a b] c]
    # *[a 8 b c]          *[[*[a b] a] c]
    # *[a 9 b c]          *[*[a c] 2 [0 1] 0 b]
    # *[a 10 [b c] d]     #[b *[a c] *[a d]]
    # *[a 11 [b c] d]     *[[*[a c] *[a d]] 0 3]
    # *[a 11 b c]         *[a c]
    def tar(noun)
      arg_error!(noun) unless noun in C[a, formula]

      case formula
      in C[C => cell, d]
        C[Tar[C[a, cell]], Tar[C[a, d]]]
      in C[A[opcode], arg]
        case opcode
        when 0
          Fas[C[arg, a]]
        when 1
          arg
        when 2
          Tar[distrib_tar(a, arg)]
        when 3
          Wut[Tar[C[a, arg]]]
        when 4
          Lus[Tar[C[a, arg]]]
        when 5
          Tis[distrib_tar(a, arg)]
        when 6
          arg_error!(noun) unless arg in C[b, C[c, d]]

          Tar[C[a, Tar[C[C[c, d], C[ZERO, Tar[C[TWO_THREE, C[ZERO, Tar[C[a, C[FOUR, C[FOUR, b]]]]]]]]]]]]
        when 7
          arg_error!(noun) unless arg in C[b, c]

          [b, c].reduce(a) { Tar[C[_1, _2]] }
        when 8
          arg_error!(noun) unless arg in C[b, c]

          Tar[C[C[Tar[C[a, b]], a], c]]
        when 9
          arg_error!(noun) unless arg in C[b, c]

          Tar[C[Tar[C[a, c]], C[TWO, C[ZERO_ONE, C[ZERO, b]]]]]
        when 10
          arg_error!(noun) unless arg in C[C[b, c], d]

          Hax[C[b, C[Tar[C[a, c]], Tar[C[a, d]]]]]
        when 11
          arg_error!(noun) unless arg in C[bc, d]

          case bc
          in C[b, c]
            # TODO: b must be computed
            Tar[C[C[Tar[C[a, c]], Tar[C[a, d]]], ZERO_THREE]]
          in A
            # TODO: bc must be computed
            Tar[C[a, d]]
          end
        else
          arg_error!(noun)
        end
      else
        arg_error!(noun)
      end
    end

    def distrib_tar(subject, arg)
      arg_error!(arg) unless arg in C[two, three]

      C[Tar[C[subject, two]], Tar[C[subject, three]]]
    end

    def arg_error!(noun) = raise ArgumentError, noun.inspect
  end
end

module Rock
  module Evaluator
    extend self

    def evaluate(expr)
      case expr
      in Op[noun]
        noun
          .then { evaluate _1 }
          .then { Reducer.reduce(expr.with(noun: _1)) }
          .then { evaluate _1 }
      in C[two, three]
        C[evaluate(two), evaluate(three)]
      in A
        expr
      else
        raise ArgumentError, expr.inspect
      end
    end
  end
end

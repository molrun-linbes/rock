module Rock
  module Evaluator
    extend self

    def evaluate(expr)
      case expr
      in Op[noun]
        noun
          .then { evaluate it }
          .then { Reducer.reduce(expr.with(noun: it)) }
          .then { evaluate it }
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

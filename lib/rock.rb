# frozen_string_literal: true

require_relative "rock/version"
require_relative "rock/structures"
require_relative "rock/reducer"
require_relative "rock/evaluator"

# Nock interpreter written in Ruby.
module Rock
  def arr_to_noun(arr)
    head = to_noun(arr.shift)

    if arr.empty?
      head
    else
      C[head, arr_to_noun(arr)]
    end
  end

  def to_noun(obj)
    case obj
    when Array
      arr_to_noun(obj)
    when Integer
      raise ArgumentError if obj.negative?

      A[obj]
    else
      raise ArgumentError
    end
  end
end

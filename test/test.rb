require "minitest/autorun"
require_relative "../lib/rock"

class TestInterpreter < Minitest::Test
  include Rock

  def ev(obj) = obj.then { to_noun _1 }.then { Tar[_1] }.then { Evaluator.evaluate _1 }

  def test_four
    assert_equal A[43], ev([42, 4, 0, 1])
  end

  def test_five
    assert_equal A[0], ev([42, [5, [0, 1], [1, 42]]])
    assert_equal A[0], ev([[42, 43], [5, [0, 2], [1, 42]]])
    assert_equal A[1], ev([[42, 43], [5, [0, 2], [0, 3]]])
  end

  def test_six
    assert_equal A[100], ev([42, 6, [5, [1, 42], [0, 1]], [1, 100], [1, 0]])
  end

  def test_seven
    assert_equal A[44], ev([42, 7, [4, 0, 1], [4, 0, 1]])
  end

  def test_eight
    assert_equal to_noun([41, 42]), ev([42, [8, [1, 41], [0, 2], [0, 3]]])
  end

  def test_nine
    assert_equal A[1], ev([[1, 4, 1, 0], [9, 1, [0, 3]]])
  end

  def test_ten
    assert_equal to_noun([[47, 48], 45, 46]), ev([[[42, 43], [45, 46]], [10, [2, 1, 47, 48], 0, 1]])
  end

  def test_eleven
    assert_equal A[42], ev([42, [11, 42, 0, 1]])
  end
end

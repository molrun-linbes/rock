module Rock
  # Atom
  A = Data.define(:one) do
    def inspect(**_) = one.inspect
    def to_s = inspect
  end

  # Cell
  C = Data.define(:two, :three) do
    def inspect(simplify: true, transparent: false)
      s = "#{two.inspect(simplify:)} #{three.inspect(simplify:, transparent: simplify)}"

      if transparent
        s
      else
        "[#{s}]"
      end
    end
  end

  Op = Data.define(:noun) { def inspect(**_) = "#{self.class.sigil}#{noun.inspect}" }
  Wut = Class.new(Op) { def self.sigil = "?" }
  Lus = Class.new(Op) { def self.sigil = "+" }
  Tis = Class.new(Op) { def self.sigil = "=" }
  Fas = Class.new(Op) { def self.sigil = "/" }
  Hax = Class.new(Op) { def self.sigil = "#" }
  Tar = Class.new(Op) { def self.sigil = "*" }

  Bottom = StandardError.new
end

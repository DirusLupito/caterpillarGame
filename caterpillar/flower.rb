require 'gosu'

class Flower
  attr_reader :x, :y, :radius

  def initialize(window)
    @radius = 20
    @x = window.width - (3 * @radius)
    @y = window.height / 2
    @image = Gosu::Image.new(File.expand_path('./images/flower.png'))
  end

  def draw
    @image.draw(@x - @radius, @y - @radius, 1)
  end
end

require 'gosu'

class Enemy
  SPEED = 4
  attr_reader :x, :y, :radius, :this_enemy_type

  def initialize(window, image_path, enemy_type)
    @radius = 20
    @this_enemy_type = enemy_type
    if @this_enemy_type == 0
      @x = rand(window.width - 2 * @radius) + @radius
      @y = 0
    else
      @x = window.width
      @y = rand(window.height - 2 * @radius) + @radius
    end
    @image = Gosu::Image.new(image_path)
  end

  def move
    if @this_enemy_type == 0
      @y += SPEED
    else
      @x -= SPEED
    end
  end

  def draw
    @image.draw(@x - @radius, @y - @radius, 1)
  end
end

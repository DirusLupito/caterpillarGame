require 'gosu'

class Butterfly
  ROTATION_SPEED = 4
  ACCELERATION = 1
  FRICTION = 0.9
  attr_reader :x, :y, :angle, :radius

def initialize(window)
    @x = 200
    @y = 200
    @angle = 0
    @image = Gosu::Image.new(File.expand_path('./images/butterfly.png'))
    @velocity_x = 1
    @velocity_y = 0
    @radius = 20
    @window = window
  end

  def draw
    @image.draw_rot(@x, @y, 1, @angle)
  end


  def flap
    @velocity_y += -0.9
    #@velocity_x += Gosu::offset_y(180, ACCELERATION)
  end

  def move
    @x += @velocity_x + 0.3
    @y += @velocity_y + 0.9
    @velocity_x *= FRICTION
    @velocity_y *= FRICTION
    if @x + @radius > @window.width
      @velocity_x = 0
      @x = @window.width - @radius
    end
    if @x <= @radius
      @velocity_x = 0
      @x = @radius
    end

    if @y + @radius > @window.height
      @velocity_y = 0
      @y = @window.height - @radius
    end
  end
end
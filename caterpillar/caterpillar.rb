require 'gosu'
require_relative 'player'
require_relative 'enemy'
require_relative 'leaf'
require_relative 'flower'
require_relative 'credit'
require_relative 'butterfly'

class Caterpillar < Gosu::Window
  WIDTH = 800
  HEIGHT = 600
  ENEMY_FREQUENCY = 0.04
  LEAF_FREQUENCY = 0.02
  NUM_LEAVES_FOR_COCOON = 1
  DICTIONARY = ["The cycle of life", "Butterflies are known to", "It takes n week for a caterpillar to become a butterfly", "In"]
  ASCII_OFFSET_TO_GOSU_KEYPRESS = 93
  TOP_TO_BOTTOM_ENEMY_TYPE_FLAG = 0
  RIGHT_TO_LEFT_ENEMY_TYPE_FLAG = 1


  def initialize
    super(WIDTH, HEIGHT)
    self.caption = 'Caterpillar'
    @background_image = Gosu::Image.new(File.expand_path('./images/start_screen.png'))
    @background_image_game = Gosu::Image.new(File.expand_path('./images/bark.jpg'))
    @background_image_cocoon = Gosu::Image.new(File.expand_path('./images/cocoon_screen.png'))
    @song = Gosu::Song.new(File.expand_path('./sounds/song.mp3'))
    @song.play(true)
    @scene = :start
  end

  def update
    case @scene
    when :game
      update_game
    when :end
      update_end
    when :butterfly
      update_butterfly
    when :cocoon
      update_cocoon
    end
  end

  def update_game
    @player.turn_left if button_down?(Gosu::KbLeft)
    @player.turn_right if button_down?(Gosu::KbRight)
    @player.accelerate if button_down?(Gosu::KbUp)
    @player.move
    @enemies.each do |enemy|
      enemy.move
    end
    @leaves.each do |leaf|
      leaf.move
    end
    if rand < ENEMY_FREQUENCY
      @enemies.push(Enemy.new(self, File.expand_path('./images/enemy.png'), TOP_TO_BOTTOM_ENEMY_TYPE_FLAG))
    end
    if rand < LEAF_FREQUENCY
      @leaves.push(Leaf.new(self))
    end

    @enemies.dup.each do |enemy|
    end
    @leaves.dup.each do |leaf|
    end

    @enemies.dup.each do |enemy|
      if enemy.y > HEIGHT + enemy.radius
        @enemies.delete(enemy)
      end
    end
    @leaves.dup.each do |leaf|
      if leaf.y > HEIGHT + leaf.radius
        @leaves.delete(leaf)
      end
    end

    initialize_cocoon_phase() if @leaves_collected >= NUM_LEAVES_FOR_COCOON

    @enemies.each do |enemy|
      distance = Gosu.distance(enemy.x, enemy.y, @player.x, @player.y)
      initialize_end(:hit_by_enemy) if distance < @player.radius + enemy.radius
    end
    @leaves.each do |leaf|
      distance = Gosu.distance(leaf.x, leaf.y, @player.x, @player.y)
      if distance < @player.radius + leaf.radius
        @leaves.delete(leaf)
        @leaves_collected += 1
      end
    end

    @required_character = DICTIONARY[@dictionary_index].downcase[@num_letters_correctly_typed]
    if button_down?(@required_character.ord - ASCII_OFFSET_TO_GOSU_KEYPRESS)
      @num_letters_correctly_typed += 1
      if @num_letters_correctly_typed == DICTIONARY[@dictionary_index].length
        @num_letters_correctly_typed = 0
        @dictionary_index = rand(DICTIONARY.length)
      end
      @string_to_be_typed = "Type this word: " + DICTIONARY[@dictionary_index].slice(@num_letters_correctly_typed..-1)
    end

    initialize_end(:off_top) if @player.y < -@player.radius
  end

  def update_end
    @credits.each do |credit|
      credit.move
    end
    if @credits.last.y < 150
      @credits.each do |credit|
        credit.reset
      end
    end
  end

  def draw
    case @scene
    when :start
      draw_start
    when :cocoon
      draw_cocoon
    when :game
      draw_game
    when :butterfly
      draw_butterfly
    when :end
      draw_end
    end
  end


  def draw_start
    @background_image.draw(0,0,0)
  end

  def draw_cocoon
    @background_image_cocoon.draw(0,0,0)
    @typed_word_font.draw(@string_to_be_typed, 10, 40, 1, 1, 1, Gosu::Color::FUCHSIA)
    @typed_word_font.draw(@type_time, 10, 10, 1, 1, 1, Gosu::Color::FUCHSIA)
  end

  def update_cocoon
    @type_time = @type_time - 1
    if (@type_time <= 0)
    initialize_end(:too_slow)
    end
    @required_character = DICTIONARY[@dictionary_index].downcase[@num_letters_correctly_typed]
    if button_down?(@required_character.ord - ASCII_OFFSET_TO_GOSU_KEYPRESS)
      @num_letters_correctly_typed += 1
      if @num_letters_correctly_typed == DICTIONARY[@dictionary_index].length
      initialize_butterfly
      end
      @string_to_be_typed = "Type this before time runs out: " + DICTIONARY[@dictionary_index].slice(@num_letters_correctly_typed..-1)
    end
  end

  def draw_end
    clip_to(50,140,700,360) do
      @credits.each do |credits|
        credits.draw
      end
    end
    draw_line(0,140,Gosu::Color::RED,WIDTH,140,Gosu::Color::RED)
    @message_font.draw(@message, 40, 40, 1, 1, 1, Gosu::Color::FUCHSIA)
    @message_font.draw(@message2, 40, 75, 1, 1, 1, Gosu::Color::FUCHSIA)
    draw_line(0,500,Gosu::Color::RED,WIDTH,500,Gosu::Color::RED)
    @message_font.draw(@bottom_message, 180, 540, 1, 1, 1, Gosu::Color::AQUA)
  end

  def draw_game
    @background_image_game.draw(0,0,0)
    @player.draw
    @enemies.each do |enemy|
      enemy.draw
    end
    @leaves.each do |leaf|
      leaf.draw
    end
    @leaf_counter_message = "Leaves eaten: #{@leaves_collected}"
    @leaf_counter_font.draw(@leaf_counter_message, 10, 10, 1, 1, 1, Gosu::Color::FUCHSIA)
    @typed_word_font.draw(@string_to_be_typed, 10, 40, 1, 1, 1, Gosu::Color::FUCHSIA)
  end

  def update_butterfly
    @butterfly.flap if button_down?(Gosu::KbUp)
    @butterfly.move

    @enemies.each do |enemy|
      enemy.move
    end
    @leaves.each do |leaf|
      leaf.move
    end
    if rand < ENEMY_FREQUENCY
      @enemies.push(Enemy.new(self, File.expand_path('./images/bird_side.png'), RIGHT_TO_LEFT_ENEMY_TYPE_FLAG))
    end

    @enemies.dup.each do |enemy|
    end

    @enemies.dup.each do |enemy|
      if enemy.y > HEIGHT + enemy.radius
        @enemies.delete(enemy)
      end
    end

    @enemies.each do |enemy|
      distance = Gosu.distance(enemy.x, enemy.y, @butterfly.x, @butterfly.y)
      initialize_end(:hit_by_enemy) if distance < @butterfly.radius + enemy.radius
    end
    distance = Gosu.distance(@flower.x, @flower.y, @butterfly.x, @butterfly.y)
    initialize_butterfly_end if distance < @butterfly.radius + @flower.radius

    initialize_end(:off_top) if @butterfly.y < -@butterfly.radius || @butterfly.y > HEIGHT + @butterfly.radius
  end

  def initialize_butterfly
    @enemies.dup.each do |enemy|
      @enemies.delete(enemy)
    end
    @flower = Flower.new(self)
    @scene = :butterfly
    @butterfly = Butterfly.new(self)
  end

  def draw_butterfly
    @background_image_game.draw(0,0,0)
    @butterfly.draw
    @flower.draw
    @enemies.each do |enemy|
      enemy.draw
    end
  end

  def button_down_butterfly(id)

  end


  def button_down(id)
    case @scene
    when :start
      button_down_start(id)
    when :cocoon
      button_down_cocoon(id)
    when :game
      button_down_game(id)
    when :butterfly
      button_down_butterfly(id)
    when :end
      button_down_end(id)
    end
  end

  def button_down_start(id)
    initialize_game
  end

  def button_down_cocoon(id)
  end


  def button_down_end(id)
    if id == Gosu::KbP
      initialize_game
    elsif id == Gosu::KbQ
      close
    end
  end

  def button_down_game(id)
    if id == Gosu::KbSpace
    end
  end

  def initialize_game
    @scene = :game
    @player = Player.new(self)
    @enemies = []
    @leaves = []
    @leaves_collected = 0
    @bullets = []
    @leaf_counter_font = Gosu::Font.new(28)
    @typed_word_font = Gosu::Font.new(28)
    @leaf_counter_message = "Leaves eaten: #{@leaves_collected}"
    @dictionary_index = rand(DICTIONARY.length)
    @string_to_be_typed = "Type this word: " + DICTIONARY[@dictionary_index]
    @num_letters_correctly_typed = 0
  end

  def initialize_cocoon_phase
    @background_image = Gosu::Image.new(File.expand_path('./images/cocoon_screen.png'))
    @type_time = 1000
    @scene = :cocoon
  end

  def initialize_butterfly_end
    @background_image = Gosu::Image.new(File.expand_path('./images/butterfly_end_screen.png'))
    @scene = :start
  end

  def initialize_end(fate)
    case fate
    when :hit_by_enemy
      @message = "You were struck"
      @message2 = "Before you were destroyed, you ate #{@leaves_collected} leaves!"
    when :off_top
      @message = "You got too close to the bird nest!"
      @message2 = "Before you were destroyed, you ate #{@leaves_collected} leaves!"
    when :too_slow
      @message = "Too slow! You failed to type the message time"
      @message2 = ""
    end
    @bottom_message = "Press P to play again or Q to quit."
    @message_font = Gosu::Font.new(28)
    @credits = []
    y = 700
    File.open(File.expand_path('./caterpillar/credits.txt')).each do |line|
      @credits.push(Credit.new(self, line.chomp, 100, y))
      y += 30

    end
    @scene = :end
  end
end

window = Caterpillar.new
window.show

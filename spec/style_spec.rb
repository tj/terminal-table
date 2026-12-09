# encoding: utf-8
require 'spec_helper'

module Terminal
  describe Table::Style do
    
    before :each do
      @table = Table.new
    end

    border_map = {
      :markdown => Terminal::Table::MarkdownBorder,
      :ascii => Terminal::Table::AsciiBorder,
      :none => Terminal::Table::NoneBorder,
      :unicode => Terminal::Table::UnicodeBorder,
      :unicode_thick_edge => Terminal::Table::UnicodeThickEdgeBorder,
      :unicode_round => Terminal::Table::UnicodeRoundBorder,
    }
    
    border_map.each do |name_sym, klass|
      it "should enumerate a #{name_sym} table" do
        @table.style.border = name_sym
        @table.style.border.should be_a klass
        @table.style.border = klass.new
        @table.style.border.should be_a klass
      end
    end

    it "raises an error for an unknown border symbol" do
      lambda { @table.style.border = :nonexistent }.should raise_error(
        RuntimeError,
        "Cannot lookup class Terminal::Table::NonexistentBorder from symbol :nonexistent"
      )
    end

    it "supports setting and isolating Style.defaults" do
      original_defaults = Terminal::Table::Style.defaults
      begin
        Terminal::Table::Style.defaults = { :padding_left => 3 }
        t1 = Table.new
        t2 = Table.new
        t1.style.padding_left.should eq 3
        t1.style.border[:x] = '='
        t2.style.border[:x].should eq '-'
      ensure
        Terminal::Table::Style.defaults = original_defaults
      end
    end

    it "invokes Style#on_change callbacks when an attribute is updated" do
      changes = []
      @table.style.on_change(:width) { |attr, val| changes << [attr, val] }
      @table.style.width = 42
      changes.should eq [[:width, 42]]
    end
    
  end
end

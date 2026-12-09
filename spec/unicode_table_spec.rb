# encoding: utf-8
require 'spec_helper'

module Terminal
  describe Table do
    before :each do
      @table = Table.new
      @table.style = { :border => Terminal::Table::UnicodeBorder.new() }

    end

    it "should select columns" do
      @table << ['foo', 'bar']
      @table << ['big foo', 'big foo bar']
      @table.column(1).should eq ['bar', 'big foo bar']
    end

    it "should select the column with headings at an index" do
      @table << [1,2,3]
      @table << [4,5,6]
      @table.column_with_headings(2).should eq [3,6]
    end

    #it "should select the columns with colspans > 1 in the index" do
    #  @table << [1,{:value => 2, :colspan => 2}]
    #  @table << [{:value => 3, :colspan => 2}, 4]
    #end

    it "should account for the colspan when selecting columns" do
      @table << [1,2,3]
      @table << [{:value => "4,5", :colspan => 2}, 6]
      @table.column_with_headings(0).should eq [1,"4,5"]
      @table.column_with_headings(1).should eq [2,"4,5"]
      @table.column_with_headings(2).should eq [3,6]
    end

    it "should render tables with colspan properly" do
      @table << [1,2,3]
      @table << [4,5,6]
      @table << [{:value => "7", :colspan => 2}, 88]
      @table.render.should eq <<-EOF.deindent
        ┌───┬───┬────┐
        │ 1 │ 2 │ 3  │
        │ 4 │ 5 │ 6  │
        │ 7     │ 88 │
        └───────┴────┘
      EOF
    end

    it "should count columns" do
      @table << [1, {:value => "2", :colspan => 2}]
      @table << [{:value => "3", :colspan => 2}, 4]
      @table.number_of_columns.should eq 3
    end

    it "should iterate columns" do
      @table << [1, 2, 3]
      @table << [4, 5, 6]
      @table.columns.should eq [[1, 4], [2, 5], [3, 6]]
    end

    it "should select columns" do
      @table.headings = ['one', 'two']
      @table << ['foo', 'bar']
      @table << ['big foo', 'big foo bar']
      @table.column(1).should eq ['bar', 'big foo bar']
    end

    it "should select columns when using hashes" do
      @table.headings = ['one', 'two']
      @table.rows = [[{ :value => 'a', :align => :left }, 1], ['b', 2], ['c', 3]]
      @table.column(0).should eq ['a', 'b', 'c']
    end

    it "should find column length" do
      @table << ['foo', 'bar', 'a']
      @table << ['big foo', 'big foo bar']
      @table.column_width(1).should eq 11
    end

    it "should find column length with headings" do
      @table.headings = ['one', 'super long heading']
      @table << ['foo', 'bar', 'a']
      @table << ['big foo', 'big foo bar']
      @table.column_width(1).should eq 18
    end

    it "should render separators" do
      @table.headings = ['Char', 'Num']
      @table << ['a', 1]
      separator = Terminal::Table::Separator.new(@table)
      # For UnicodeBorder this now defaults to a :div border_type
      separator.render.should eq '├────────────┤'
    end

    it "should add separator" do
      @table << ['a', 1]
      @table.add_separator
      @table << ['b', 2]
      @table.rows.size.should eq 2
    end

    it "should render an empty table properly" do
      @table.render.should eq <<-EOF.deindent
       ┌┐
       └┘
      EOF
    end

    it "should render properly" do
      @table.headings = ['Char', 'Num']
      @table << ['a', 1]
      @table << ['b', 2]
      @table << ['c', 3]
      @table.render.should eq <<-EOF.deindent
       ┌──────┬─────┐
       │ Char │ Num │
       ╞══════╪═════╡
       │ a    │ 1   │
       │ b    │ 2   │
       │ c    │ 3   │
       └──────┴─────┘
      EOF
    end

    it "should render styles properly" do
      @table.headings = ['Char', 'Num']
      @table.style = {
        :padding_left => 0, :padding_right => 2,
        :margin_left => 'y' * 2
      }
      @table.style.border[:ai] = "x"
      @table.style.border[:y]  = ":"
      @table.style.border[:nw] = "1"
      @table.style.border[:ne] = "2"
      @table.style.border[:sw] = "3"
      @table.style.border[:se] = "4"
      @table.style.border[:s] = "^"
      @table.style.border[:aw] = "5"
      @table.style.border[:ae] = "6"
      
      @table << ['a', 1]
      @table << ['b', 2]
      @table << ['c', 3]
      @table.style.padding_right.should eq 2

      @table.render.should eq <<-EOF.deindent
       yy1──────┬─────2
       yy│Char  :Num  │
       yy5══════x═════6
       yy│a     :1    │
       yy│b     :2    │
       yy│c     :3    │
       yy3──────^─────4
      EOF
    end


    it "should render default alignment properly" do
      @table.headings = ['Character', 'Num']
      @table << ['a', 1]
      @table << ['b', 2]
      @table << ['c', 3]
      @table.style.width = 21
      @table.style.alignment = :right

      @table.render.should eq <<-EOF.deindent
       ┌───────────┬───────┐
       │ Character │   Num │
       ╞═══════════╪═══════╡
       │         a │     1 │
       │         b │     2 │
       │         c │     3 │
       └───────────┴───────┘
      EOF
    end

    it "should render width properly" do
      @table.headings = ['Char', 'Num']
      @table << ['a', 1]
      @table << ['b', 2]
      @table << ['c', 3]
      @table.style.width = 21
      @table.render.should eq <<-EOF.deindent
        ┌─────────┬─────────┐
        │ Char    │ Num     │
        ╞═════════╪═════════╡
        │ a       │ 1       │
        │ b       │ 2       │
        │ c       │ 3       │
        └─────────┴─────────┘
      EOF
    end

    it "should raise an error if the table width exceeds style width" do
      @table.headings = ['Char', 'Num']
      @table << ['a', 1]
      @table << ['b', 2]
      @table << ['c', 3]
      @table << ['d', 'x' * 22]
      @table.style.width = 21
      lambda { @table.render }.should raise_error "Table width exceeds wanted width of 21 characters."
    end

    it "should render title properly" do
      @table.title = "Title"
      @table.headings = ['Char', 'Num']
      @table << ['a', 1]
      @table << ['b', 2]
      @table << ['c', 3]
      @table.render.should eq <<-EOF.deindent
        ┌────────────┐
        │   Title    │
        ├──────┬─────┤
        │ Char │ Num │
        ╞══════╪═════╡
        │ a    │ 1   │
        │ b    │ 2   │
        │ c    │ 3   │
        └──────┴─────┘
      EOF
    end

    it "should render properly without headings" do
      @table << ['a', 1]
      @table << ['b', 2]
      @table << ['c', 3]
      @table.render.should eq <<-EOF.deindent
        ┌───┬───┐
        │ a │ 1 │
        │ b │ 2 │
        │ c │ 3 │
        └───┴───┘
      EOF
    end

    it "should render separators" do
      @table.headings = ['Char', 'Num']
      @table << ['a', 1]
      @table << ['b', 2]
      @table.add_separator
      @table << ['c', 3]
      @table.render.should eq <<-EOF.deindent
       ┌──────┬─────┐
       │ Char │ Num │
       ╞══════╪═════╡
       │ a    │ 1   │
       │ b    │ 2   │
       ├──────┼─────┤
       │ c    │ 3   │
       └──────┴─────┘
      EOF
    end

    it "should align columns with separators" do
      @table.headings = ['Char', 'Num']
      @table << ['a', 1]
      @table << ['b', 2]
      @table.add_separator
      @table << ['c', 3]
      @table.align_column 1, :right
      @table.render.should eq <<-EOF.deindent
       ┌──────┬─────┐
       │ Char │ Num │
       ╞══════╪═════╡
       │ a    │   1 │
       │ b    │   2 │
       ├──────┼─────┤
       │ c    │   3 │
       └──────┴─────┘
      EOF
    end


    it "should render properly using block syntax" do
      table = Terminal::Table.new do |t|
        t << ['a', 1]
        t << ['b', 2]
        t << ['c', 3]
      end
      table.render.should eq <<-EOF.deindent
        +---+---+
        | a | 1 |
        | b | 2 |
        | c | 3 |
        +---+---+
      EOF
    end

    it "should render properly using instance_eval block syntax" do
      table = Terminal::Table.new do
        add_row ['a', 1]
        add_row ['b', 2]
        add_row ['c', 3]
      end
      table.render.should eq <<-EOF.deindent
        +---+---+
        | a | 1 |
        | b | 2 |
        | c | 3 |
        +---+---+
      EOF
    end

    it "should render multi-row headings properly" do
      @table.headings = [['Char', 'Num'], [{ :value => "2nd heading", :colspan => 2 }]]
      @table << ['a', 1]
      @table << ['b', 2]
      @table << ['c', 3]
      @table.render.should eq <<-EOF.deindent
       ┌──────┬──────┐
       │ Char │ Num  │
       ╞══════╧══════╡
       │ 2nd heading │
       ╞══════╤══════╡
       │ a    │ 1    │
       │ b    │ 2    │
       │ c    │ 3    │
       └──────┴──────┘
      EOF
    end

    it "should allows a hash of options for creation" do
      headings = ['Char', 'Num']
      rows = [['a', 1], ['b', 2], ['c', 3]]
      Terminal::Table.new(:rows => rows, :headings => headings).render.should eq <<-EOF.deindent
        +------+-----+
        | Char | Num |
        +------+-----+
        | a    | 1   |
        | b    | 2   |
        | c    | 3   |
        +------+-----+
      EOF
    end

    it "should flex for large cells" do
      @table.headings = ['Just some characters', 'Num']
      @table.rows = [['a', 1], ['b', 2], ['c', 3]]
      @table.render.should eq <<-EOF.deindent
       ┌──────────────────────┬─────┐
       │ Just some characters │ Num │
       ╞══════════════════════╪═════╡
       │ a                    │ 1   │
       │ b                    │ 2   │
       │ c                    │ 3   │
       └──────────────────────┴─────┘
      EOF
    end

    it "should allow alignment of headings and cells" do
      @table.headings = ['Characters', {:value => 'Nums', :alignment => :right} ]
      @table << [{:value => 'a', :alignment => :center}, 1]
      @table << ['b', 222222222222222]
      @table << ['c', 3]
      @table.render.should eq <<-EOF.deindent
       ┌────────────┬─────────────────┐
       │ Characters │            Nums │
       ╞════════════╪═════════════════╡
       │     a      │ 1               │
       │ b          │ 222222222222222 │
       │ c          │ 3               │
       └────────────┴─────────────────┘
      EOF

    end

    it "should align columns, but allow specifics to remain" do
      @table.headings = ['Just some characters', 'Num']
      @table.rows = [[{:value => 'a', :alignment => :left}, 1], ['b', 2], ['c', 3]]
      @table.align_column 0, :center
      @table.align_column 1, :right
      @table.render.should eq <<-EOF.deindent
        ┌──────────────────────┬─────┐
        │ Just some characters │ Num │
        ╞══════════════════════╪═════╡
        │ a                    │   1 │
        │          b           │   2 │
        │          c           │   3 │
        └──────────────────────┴─────┘
      EOF
    end

    describe "#==" do
      it "should be equal to itself" do
        t = Table.new
        t.should eq t
      end

     # it "should be equal with two empty tables" do
     #   table_one = Table.new
     #   table_two = Table.new
     #
     #   table_one.should eq table_two
     #   table_two.should eq table_one
     # end

      it "should not be equal with different headings" do
        table_one = Table.new
        table_two = Table.new

        table_one.headings << "a"

        table_one.should_not eq table_two
        table_two.should_not eq table_one
      end

      it "should not be equal with different rows" do
        table_one = Table.new
        table_two = Table.new

        table_one.should_not eq table_two
        table_two.should_not eq table_one
      end

      it "should not be equal if the other object does not respond_to? :headings" do
        table_one = Table.new
        table_two = Object.new
        allow(table_two).to receive(:rows).and_return([])
        table_one.should_not eq table_two
      end

      it "should not be equal if the other object does not respond_to? :rows" do
        table_one = Table.new
        table_two = Object.new
        allow(table_two).to receive(:rows).and_return([])
        table_one.should_not eq table_two
      end
    end

    it "should handle colspan inside heading" do
      @table.headings = ['one', { :value => 'two', :alignment => :center, :colspan => 2}]
      @table.rows = [['a', 1, 2], ['b', 3, 4], ['c', 3, 4]]
      @table.render.should eq <<-EOF.deindent
        ┌─────┬───────┐
        │ one │  two  │
        ╞═════╪═══╤═══╡
        │ a   │ 1 │ 2 │
        │ b   │ 3 │ 4 │
        │ c   │ 3 │ 4 │
        └─────┴───┴───┘
      EOF
    end

    it "should handle colspan inside cells" do
      @table.headings = ['one', 'two', 'three']
      @table.rows = [['a', 1, 2], ['b', 3, 4], [{:value => "joined", :colspan => 2,:alignment => :center}, 'c']]
      @table.render.should eq <<-EOF.deindent
        ┌─────┬─────┬───────┐
        │ one │ two │ three │
        ╞═════╪═════╪═══════╡
        │ a   │ 1   │ 2     │
        │ b   │ 3   │ 4     │
        │  joined   │ c     │
        └───────────┴───────┘
      EOF
    end

    it "should handle colspan inside cells regardless of colspan position" do
      @table.headings = ['one', 'two', 'three']
      @table.rows = [['a', 1, 2], ['b', 3, 4], ['c', {:value => "joined", :colspan => 2,:alignment => :center}]]
      @table.render.should eq <<-EOF.deindent
        ┌─────┬─────┬───────┐
        │ one │ two │ three │
        ╞═════╪═════╪═══════╡
        │ a   │ 1   │ 2     │
        │ b   │ 3   │ 4     │
        │ c   │   joined    │
        └─────┴─────────────┘
      EOF
    end

    it "should handle overflowing colspans" do
      @table.headings = ['one', 'two', 'three']
      @table.rows = [['a', 1, 2], ['b', 3, 4], ['c', {:value => "joined that is very very long", :colspan => 2,:alignment => :center}]]
      @table.render.should eq <<-EOF.deindent
        ┌─────┬───────────────┬───────────────┐
        │ one │ two           │ three         │
        ╞═════╪═══════════════╪═══════════════╡
        │ a   │ 1             │ 2             │
        │ b   │ 3             │ 4             │
        │ c   │ joined that is very very long │
        └─────┴───────────────────────────────┘
      EOF
    end

    it "should only increase column size for multi-column if it is unavoidable" do
      @table << [12345,2,3]
      @table << [{:value => 123456789, :colspan => 2}, 4]
      @table.render.should eq <<-EOF.deindent
        ┌───────┬───┬───┐
        │ 12345 │ 2 │ 3 │
        │ 123456789 │ 4 │
        └───────────┴───┘
      EOF
    end

    it "should handle extreme case with complex table layout" do
      @table << [1, 2, 33, 4]
      @table << [12345, {:value => 54321, :colspan => 2}, '']
      @table << [{:value => 123456789, :colspan => 2}, 4, '']
      @table << [{:value => 123, :colspan => 2}, {:value => 444444444, :colspan => 2}]
      @table << [{:value => 0, :colspan => 3}, '']
      @table.render.should eq <<-EOF.deindent
        ┌───────┬───┬─────┬─────┐
        │ 1     │ 2 │ 33  │ 4   │
        │ 12345 │ 54321   │     │
        │ 123456789 │ 4   │     │
        │ 123       │ 444444444 │
        │ 0               │     │
        └─────────────────┴─────┘
      EOF
    end

    it "should try to evenly divide contents over colspans" do
      @table << [1, 2, 3]
      @table << [4, {:value => 5555555, :colspan => 2}]
      @table << [{:value => 66666666 , :colspan => 2}, 777]
      @table << [{:value => 20202020202020202020, :colspan => 3}]
      @table.render.should eq <<-EOF.deindent
        ┌───────┬───────┬──────┐
        │ 1     │ 2     │ 3    │
        │ 4     │ 5555555      │
        │ 66666666      │ 777  │
        │ 20202020202020202020 │
        └──────────────────────┘
      EOF
    end

    it "should handle colspan 1" do
      @table.headings = ['name', { :value => 'values', :colspan => 1}]
      @table.rows = [['a', 1], ['b', 4], ['c', 7]]
      @table.render.should eq <<-EOF.deindent
        ┌──────┬────────┐
        │ name │ values │
        ╞══════╪════════╡
        │ a    │ 1      │
        │ b    │ 4      │
        │ c    │ 7      │
        └──────┴────────┘
      EOF
    end

    it "should handle big colspan" do
      @table.headings = ['name', { :value => 'values', :alignment => :right, :colspan => 3}]
      @table.headings = ['name', { :value => 'values', :colspan => 3}]
      @table.rows = [['a', 1, 2, 3], ['b', 4, 5, 6], ['c', 7, 8, 9]]

      @table.render.should eq <<-EOF.deindent
        ┌──────┬───────────┐
        │ name │ values    │
        ╞══════╪═══╤═══╤═══╡
        │ a    │ 1 │ 2 │ 3 │
        │ b    │ 4 │ 5 │ 6 │
        │ c    │ 7 │ 8 │ 9 │
        └──────┴───┴───┴───┘
      EOF
    end

    it "should handle multiple colspan" do
      @table.headings = [
        'name',
        { :value => 'Values', :alignment => :right, :colspan => 2},
        { :value => 'Other values', :alignment => :right, :colspan => 2},
        { :value => 'Column 3', :alignment => :right, :colspan => 2}
      ]

      3.times do |row_index|
        row = ["row ##{row_index+1}"]
        6.times do |i|
          row << row_index*6 + i
        end
        @table.add_row(row)
      end

      @table.render.should eq <<-EOF.deindent
        ┌────────┬─────────┬──────────────┬──────────┐
        │ name   │  Values │ Other values │ Column 3 │
        ╞════════╪════╤════╪═══════╤══════╪═════╤════╡
        │ row #1 │ 0  │ 1  │ 2     │ 3    │ 4   │ 5  │
        │ row #2 │ 6  │ 7  │ 8     │ 9    │ 10  │ 11 │
        │ row #3 │ 12 │ 13 │ 14    │ 15   │ 16  │ 17 │
        └────────┴────┴────┴───────┴──────┴─────┴────┘
      EOF
    end

    it "should render a table with only X cell borders" do
      #@table.style = {:border_x => "-", :border_y => "", :border_i => ""}
      @table.style.remove_verticals  # new methodology is to use remove_verticals method.

      @table.headings = ['name', { :value => 'values', :alignment => :right, :colspan => 3}]
      @table.headings = ['name', { :value => 'values', :colspan => 3}]
      @table.rows = [['a', 1, 2, 3], ['b', 4, 5, 6], ['c', 7, 8, 9]]
      @table.render.should eq <<-EOF.strip
───────────────
 name  values
═══════════════
 a     1  2  3
 b     4  5  6
 c     7  8  9
───────────────
      EOF
    end

    it "should render a table without cell borders" do
      #@table.style = {:border_x => "", :border_y => "", :border_i => ""}
      @table.style.remove_verticals    # new methodology is to use remove_verticals method.
      @table.style.remove_horizontals  # new methodology is to use remove_horizontal method.
      
      @table.headings = ['name', { :value => 'values', :alignment => :right, :colspan => 3}]
      @table.headings = ['name', { :value => 'values', :colspan => 3}]
      @table.rows = [['a', 1, 2, 3], ['b', 4, 5, 6], ['c', 7, 8, 9]]

      @table.render.should eq <<-EOF

 name  values

 a     1  2  3
 b     4  5  6
 c     7  8  9
      EOF
    end

    it "should render a table with all separators" do
      @table.style = {:all_separators => true}
      @table.headings = ['name', { :value => 'values', :alignment => :right, :colspan => 3}]
      @table.headings = ['name', { :value => 'values', :colspan => 3}]
      @table.rows = [['a', 1, 2, 3], ['b', 4, 5, 6], ['c', 7, 8, 9]]

      @table.render.should eq <<-EOF.deindent
        ┌──────┬───────────┐
        │ name │ values    │
        ╞══════╪═══╤═══╤═══╡
        │ a    │ 1 │ 2 │ 3 │
        ├──────┼───┼───┼───┤
        │ b    │ 4 │ 5 │ 6 │
        ├──────┼───┼───┼───┤
        │ c    │ 7 │ 8 │ 9 │
        └──────┴───┴───┴───┘
      EOF
    end

    it "should render a table with fullwidth characters" do
      @table.headings = ['COL 1', 'ＣＯＬ ２', 'COL ３', 'ＣＯＬ４']
      @table << ['中文', 'にっぽんご', '한국어', 'ＡＢＣ']
      @table << ['Chinese','Japanese','Korean', '.......']
      @table.render.should eq <<-EOF.deindent
        ┌─────────┬────────────┬────────┬──────────┐
        │ COL 1   │ ＣＯＬ ２  │ COL ３ │ ＣＯＬ４ │
        ╞═════════╪════════════╪════════╪══════════╡
        │ 中文    │ にっぽんご │ 한국어 │ ＡＢＣ   │
        │ Chinese │ Japanese   │ Korean │ .......  │
        └─────────┴────────────┴────────┴──────────┘
      EOF
    end

    it "should allow to not generate top border" do
      @table.style = { :border_top => false }
      @table.headings = ['name', 'value']
      @table.rows = [['a', 1], ['b', 2], ['c', 3]]
      @table.render.should eq <<-EOF.deindent
        │ name │ value │
        ╞══════╪═══════╡
        │ a    │ 1     │
        │ b    │ 2     │
        │ c    │ 3     │
        └──────┴───────┘
      EOF
    end

    it "should allow to not generate bottom border" do
      @table.style = { :border_bottom => false }
      @table.headings = ['name', 'value']
      @table.rows = [['a', 1], ['b', 2], ['c', 3]]
      @table.render.should eq <<-EOF.deindent
        ┌──────┬───────┐
        │ name │ value │
        ╞══════╪═══════╡
        │ a    │ 1     │
        │ b    │ 2     │
        │ c    │ 3     │
      EOF
    end

    it "should be able to make a footer row" do
      @table.headings = ['name', 'value']
      @table.rows = [['a', 1], ['b', 2], ['c', 3]]
      @table.add_separator(border_type: :double)
      @table.add_row ['tot', 6]
      @table.render.should eq <<-EOF.deindent
        ┌──────┬───────┐
        │ name │ value │
        ╞══════╪═══════╡
        │ a    │ 1     │
        │ b    │ 2     │
        │ c    │ 3     │
        ╞══════╪═══════╡
        │ tot  │ 6     │
        └──────┴───────┘
      EOF
    end
    
    it "should be able to change separators after elaboration" do
      @table.style = { all_separators: true }
      @table.title = 'Animals'
      @table.headings = ['name', 'value']
      @table.rows = [['rat', 1], ['cat', 2], ['dog', 3]]
      @table.add_row ['totl', 6]
      # Elaborate here, and we will modify the border-types
      # post elaboration.
      rows = @table.elaborate_rows
      rows[2].border_type = :heavy # emphasize below title
      rows[4].border_type = :div # de-emphasize below header
      rows[-3].border_type = :double # emphasize above footer
      @table.render.should eq <<-EOF.deindent
        ┌──────────────┐
        │   Animals    │
        ┝━━━━━━┯━━━━━━━┥
        │ name │ value │
        ├──────┼───────┤
        │ rat  │ 1     │
        ├──────┼───────┤
        │ cat  │ 2     │
        ├──────┼───────┤
        │ dog  │ 3     │
        ╞══════╪═══════╡
        │ totl │ 6     │
        └──────┴───────┘
      EOF
     end

    it "preserves elaborated separator changes across renders until the table changes" do
      @table.style = { all_separators: true }
      @table.rows = [['rat', 1], ['cat', 2]]
      rows = @table.elaborate_rows
      rows[2].border_type = :heavy
      expected = <<-EOF.deindent
        ┌─────┬───┐
        │ rat │ 1 │
        ┝━━━━━┿━━━┥
        │ cat │ 2 │
        └─────┴───┘
      EOF
      @table.render.should eq expected
      @table.render.should eq expected

      @table.add_row ['dog', 3]
      @table.render.should eq <<-EOF.deindent
        ┌─────┬───┐
        │ rat │ 1 │
        ├─────┼───┤
        │ cat │ 2 │
        ├─────┼───┤
        │ dog │ 3 │
        └─────┴───┘
      EOF
    end

    it "should be able manually specify separator borders" do
      @table.style = { border: :unicode_round }
      @table.title = 'Animals'
      @table.headings = ['name', 'value']
      @table.add_row ['rat', 1]
      @table.add_separator
      @table.add_row ['cat', 2]
      @table.add_separator(border_type: :bold)
      @table.add_row ['dog', 3]
      @table.add_separator(border_type: :double)
      @table.add_row ['totl', 6]
      @table.render.should eq <<-EOF.deindent
        ╭──────────────╮
        │   Animals    │
        ├──────┬───────┤
        │ name │ value │
        ╞══════╪═══════╡
        │ rat  │ 1     │
        ├──────┼───────┤
        │ cat  │ 2     │
        ┝━━━━━━┿━━━━━━━┥
        │ dog  │ 3     │
        ╞══════╪═══════╡
        │ totl │ 6     │
        ╰──────┴───────╯
      EOF
     end
    
    it "should test many separator borders" do
      @table.style = { border: :unicode_thick_edge }
      @table.title = 'Borders'
      @table.headings = ['name', 'value']
      @table.add_row ['1st', 1]
      @table.add_separator(border_type: :heavy)
      @table.add_separator(border_type: :heavy_dash)
      @table.add_separator(border_type: :heavy_dot3)
      @table.add_separator(border_type: :heavy_dot4)
      @table.add_separator(border_type: :thick)
      @table.add_separator(border_type: :thick_dash)
      @table.add_separator(border_type: :thick_dot3)
      @table.add_separator(border_type: :thick_dot4)
      @table.add_separator(border_type: :bold)
      @table.add_separator(border_type: :bold_dash)
      @table.add_separator(border_type: :bold_dot3)
      @table.add_separator(border_type: :bold_dot4)
      @table.add_separator(border_type: :dash)
      @table.add_separator(border_type: :dot3)
      @table.add_separator(border_type: :dot4)
      @table.add_separator(border_type: :double)
      @table.add_row ['last', 'N']
      @table.render.should eq <<-EOF.deindent
        ┏━━━━━━━━━━━━━━┓
        ┃   Borders    ┃
        ┠──────┬───────┨
        ┃ name │ value ┃
        ┣══════╪═══════┫
        ┃ 1st  │ 1     ┃
        ┣━━━━━━┷━━━━━━━┫
        ┣╍╍╍╍╍╍╍╍╍╍╍╍╍╍┫
        ┣┅┅┅┅┅┅┅┅┅┅┅┅┅┅┫
        ┣┉┉┉┉┉┉┉┉┉┉┉┉┉┉┫
        ┣━━━━━━━━━━━━━━┫
        ┣╍╍╍╍╍╍╍╍╍╍╍╍╍╍┫
        ┣┅┅┅┅┅┅┅┅┅┅┅┅┅┅┫
        ┣┉┉┉┉┉┉┉┉┉┉┉┉┉┉┫
        ┣━━━━━━━━━━━━━━┫
        ┣╍╍╍╍╍╍╍╍╍╍╍╍╍╍┫
        ┣┅┅┅┅┅┅┅┅┅┅┅┅┅┅┫
        ┣┉┉┉┉┉┉┉┉┉┉┉┉┉┉┫
        ┠╌╌╌╌╌╌╌╌╌╌╌╌╌╌┨
        ┠┄┄┄┄┄┄┄┄┄┄┄┄┄┄┨
        ┠┈┈┈┈┈┈┈┈┈┈┈┈┈┈┨
        ┣══════╤═══════┫
        ┃ last │ N     ┃
        ┗━━━━━━┷━━━━━━━┛
      EOF
    end
    
    it "should allow headings with no rows (issue #118.a)" do
      @table.headings = ['a', 'b', 'c', 'd']
      @table.render.should eq <<-EOF.deindent
       ┌───┬───┬───┬───┐
       │ a │ b │ c │ d │
       ╞═══╧═══╧═══╧═══╡
       └───────────────┘
      EOF
    end
    
    it "should allow multiple headings with no rows (issue #118.b)" do
      @table.headings = [['a', 'b', 'c', 'd'], ['cat','dog','frog','mouse']]
      @table.render.should eq <<-EOF.deindent
       ┌─────┬─────┬──────┬───────┐
       │ a   │ b   │ c    │ d     │
       ╞═════╪═════╪══════╪═══════╡
       │ cat │ dog │ frog │ mouse │
       ╞═════╧═════╧══════╧═══════╡
       └──────────────────────────┘
      EOF
    end

    it "should not create spurrious vertical intersections for adjacent separators (issue #118.c)" do
      @table.add_separator
      @table.add_separator
      @table.add_row ['x','y','z']
      @table.add_separator
      @table.add_separator
      @table.render.should eq <<-EOF.deindent
       ┌───────────┐
       ├───────────┤
       ├───┬───┬───┤
       │ x │ y │ z │
       ├───┴───┴───┤
       ├───────────┤
       └───────────┘
       EOF
    end

    it "renders unicode borders without left and right outer edges" do
      @table.style = { :border_left => false, :border_right => false }
      @table.headings = ['name', 'value']
      @table.rows = [['a', 1], ['b', 2]]
      @table.render.should eq <<-EOF.chomp
──────┬───────
 name │ value
══════╪═══════
 a    │ 1
 b    │ 2
──────┴───────
      EOF
    end

    it "raises ArgumentError for an invalid unicode separator border_type" do
      @table.add_row ['a', 1]
      @table.add_separator(border_type: :not_a_real_style)
      @table.add_row ['b', 2]
      lambda { @table.render }.should raise_error(ArgumentError, /Border type is :not_a_real_style/)
    end

    it "renders dash and dot unicode separator variants" do
      @table.add_row ['a', 1]
      @table.add_separator(border_type: :dash)
      @table.add_row ['b', 2]
      @table.add_separator(border_type: :dot3)
      @table.add_row ['c', 3]
      @table.add_separator(border_type: :thick_dot4)
      @table.add_row ['d', 4]
      @table.render.should eq <<-EOF.deindent
        ┌───┬───┐
        │ a │ 1 │
        ├╌╌╌┼╌╌╌┤
        │ b │ 2 │
        ├┄┄┄┼┄┄┄┤
        │ c │ 3 │
        ┝┉┉┉┿┉┉┉┥
        │ d │ 4 │
        └───┴───┘
      EOF
    end

    it "aligns wide CJK characters with ANSI colors and center/right alignment" do
      @table.headings = ['項目', '値']
      @table.rows = [
        [{ :value => "\e[32m日本\e[0m", :alignment => :center }, { :value => 10, :alignment => :right }],
        [{ :value => "a", :alignment => :right }, { :value => "\e[31m語\e[0m", :alignment => :center }]
      ]
      @table.render.should eq <<-EOF.deindent
        ┌──────┬────┐
        │ 項目 │ 値 │
        ╞══════╪════╡
        │ \e[32m日本\e[0m │ 10 │
        │    a │ \e[31m語\e[0m │
        └──────┴────┘
      EOF
    end
    
  end
end

# encoding: utf-8
require 'spec_helper'

module Terminal
  describe Table do
    before :each do
      @table = Table.new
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
        +---+---+----+
        | 1 | 2 | 3  |
        | 4 | 5 | 6  |
        | 7     | 88 |
        +-------+----+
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

    it "should return an empty array when selecting a column out of range" do
      @table << [1, 2]
      @table << [3, 4]
      @table.column(2).should eq []
      @table.column(5).should eq []
      @table.column(-1).should eq []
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
      separator.render.should eq '+------------+'
    end

    it "should add separator" do
      @table << ['a', 1]
      @table.add_separator
      @table << ['b', 2]
      @table.rows.size.should eq 2
    end

    it "should render an empty table properly" do
      @table.render.should eq <<-EOF.deindent
        ++
        ++
      EOF
    end

    it "should render properly" do
      @table.headings = ['Char', 'Num']
      @table << ['a', 1]
      @table << ['b', 2]
      @table << ['c', 3]
      @table.render.should eq <<-EOF.deindent
        +------+-----+
        | Char | Num |
        +------+-----+
        | a    | 1   |
        | b    | 2   |
        | c    | 3   |
        +------+-----+
      EOF
    end

    it "should replace illegal unicode characters" do
      @table.headings = ["\xAE"]
      @table << ['a']
      @table.render.should eq <<-EOF.deindent
        +---+
        | � |
        +---+
        | a |
        +---+
      EOF
    end

    it "should render styles properly" do
      @table.headings = ['Char', 'Num']
      @table.style = {
        :border_x => "=", :border_y => ":", :border_i => "x",
        :padding_left => 0, :padding_right => 2,
        :margin_left => 'y' * 2
      }
      @table << ['a', 1]
      @table << ['b', 2]
      @table << ['c', 3]
      @table.style.padding_right.should eq 2

      @table.render.should eq <<-EOF.deindent
        yyx======x=====x
        yy:Char  :Num  :
        yyx======x=====x
        yy:a     :1    :
        yy:b     :2    :
        yy:c     :3    :
        yyx======x=====x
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
        +-----------+-------+
        | Character |   Num |
        +-----------+-------+
        |         a |     1 |
        |         b |     2 |
        |         c |     3 |
        +-----------+-------+
      EOF
    end

    it "should render width properly" do
      @table.headings = ['Char', 'Num']
      @table << ['a', 1]
      @table << ['b', 2]
      @table << ['c', 3]
      @table.style.width = 21
      @table.render.should eq <<-EOF.deindent
        +---------+---------+
        | Char    | Num     |
        +---------+---------+
        | a       | 1       |
        | b       | 2       |
        | c       | 3       |
        +---------+---------+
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
        +------------+
        |   Title    |
        +------+-----+
        | Char | Num |
        +------+-----+
        | a    | 1   |
        | b    | 2   |
        | c    | 3   |
        +------+-----+
      EOF
    end

    it "should render properly without headings" do
      @table << ['a', 1]
      @table << ['b', 2]
      @table << ['c', 3]
      @table.render.should eq <<-EOF.deindent
        +---+---+
        | a | 1 |
        | b | 2 |
        | c | 3 |
        +---+---+
      EOF
    end

    it "should render separators" do
      @table.headings = ['Char', 'Num']
      @table << ['a', 1]
      @table << ['b', 2]
      @table.add_separator
      @table << ['c', 3]
      @table.render.should eq <<-EOF.deindent
        +------+-----+
        | Char | Num |
        +------+-----+
        | a    | 1   |
        | b    | 2   |
        +------+-----+
        | c    | 3   |
        +------+-----+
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
        +------+-----+
        | Char | Num |
        +------+-----+
        | a    |   1 |
        | b    |   2 |
        +------+-----+
        | c    |   3 |
        +------+-----+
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
        +------+------+
        | Char | Num  |
        +------+------+
        | 2nd heading |
        +------+------+
        | a    | 1    |
        | b    | 2    |
        | c    | 3    |
        +------+------+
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
        +----------------------+-----+
        | Just some characters | Num |
        +----------------------+-----+
        | a                    | 1   |
        | b                    | 2   |
        | c                    | 3   |
        +----------------------+-----+
      EOF
    end

    it "should allow alignment of headings and cells" do
      @table.headings = ['Characters', {:value => 'Nums', :alignment => :right} ]
      @table << [{:value => 'a', :alignment => :center}, 1]
      @table << ['b', 222222222222222]
      @table << ['c', 3]
      @table.render.should eq <<-EOF.deindent
        +------------+-----------------+
        | Characters |            Nums |
        +------------+-----------------+
        |     a      | 1               |
        | b          | 222222222222222 |
        | c          | 3               |
        +------------+-----------------+
      EOF

    end

    it "should align columns, but allow specifics to remain" do
      @table.headings = ['Just some characters', 'Num']
      @table.rows = [[nil, 0], [{:value => 'a', :alignment => :left}, nil], ['b', 2], ['c', 3]]
      @table.align_column 0, :center
      @table.align_column 1, :right
      @table.render.should eq <<-EOF.deindent
        +----------------------+-----+
        | Just some characters | Num |
        +----------------------+-----+
        |                      |   0 |
        | a                    |     |
        |          b           |   2 |
        |          c           |   3 |
        +----------------------+-----+
      EOF
    end

    it "should align columns taking colspan into account" do
      @table.headings = ['xxx'] * 4
      @table.rows = [
        [1, 2, 3, 4],
        [5, {:value => 6, :colspan => 2}, 7],
        [{:value => 8, :colspan => 2}, 9, :a],
        [{:value => :b, :colspan => 2}, {:value => :c, :colspan => 2}],
        [{:value => :d, :colspan => 3}, :e],
      ]
      @table.align_column 3, :right
      @table.render.should eq <<-EOF.deindent
        +-----+-----+-----+-----+
        | xxx | xxx | xxx | xxx |
        +-----+-----+-----+-----+
        | 1   | 2   | 3   |   4 |
        | 5   | 6         |   7 |
        | 8         | 9   |   a |
        | b         |         c |
        | d               |   e |
        +-----------------+-----+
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

      it "should return false for objects that are not tables" do
        (Table.new == Object.new).should be(false)
      end
    end

    describe "after render" do
      it "renders new rows when rows are replaced" do
        @table.rows = [[1, 2]]
        @table.render
        @table.rows = [[3, 4]]
        @table.render.should eq <<-EOF.deindent
          +---+---+
          | 3 | 4 |
          +---+---+
        EOF
      end

      it "renders rows added after a render" do
        @table.rows = [[1, 2]]
        @table.render
        @table.add_row [3, 4]
        @table.render.should eq <<-EOF.deindent
          +---+---+
          | 1 | 2 |
          | 3 | 4 |
          +---+---+
        EOF
      end

      it "renders headings and a title set after a render" do
        @table.rows = [[1, 2]]
        @table.render
        @table.headings = ["A", "B"]
        @table.title = "T"
        @table.render.should eq <<-EOF.deindent
          +-------+
          |   T   |
          +---+---+
          | A | B |
          +---+---+
          | 1 | 2 |
          +---+---+
        EOF
      end

      it "renders a separator and a row added after a render" do
        @table.rows = [[1, 2], [3, 4]]
        @table.render
        @table.add_separator
        @table.add_row [5, 6]
        @table.render.should eq <<-EOF.deindent
          +---+---+
          | 1 | 2 |
          | 3 | 4 |
          +---+---+
          | 5 | 6 |
          +---+---+
        EOF
      end

      it "renders separators enabled through the style after a render" do
        @table.rows = [[1, 2], [3, 4]]
        @table.render
        @table.style.all_separators = true
        @table.render.should eq <<-EOF.deindent
          +---+---+
          | 1 | 2 |
          +---+---+
          | 3 | 4 |
          +---+---+
        EOF
      end

      it "renders a border removed through the style after a render" do
        @table.rows = [[1, 2]]
        @table.render
        @table.style.border_top = false
        @table.render.should eq <<-EOF.deindent
          | 1 | 2 |
          +---+---+
        EOF
      end

      it "renders a border mutated directly on style.border after a render" do
        @table.rows = [[1, 2]]
        @table.render
        @table.style.border.top = false
        @table.render.should eq <<-EOF.deindent
          | 1 | 2 |
          +---+---+
        EOF
      end

      it "recalculates column widths when padding changes after a render" do
        @table.rows = [[{ value: "abcdef", colspan: 2 }], ["a", "b"]]
        @table.render
        @table.style.padding_left = 3
        @table.render.should eq <<-EOF.deindent
          +-----------+
          |   abcdef  |
          |   a |   b |
          +-----+-----+
        EOF
      end

      it "does not retain stale column widths when column count shrinks" do
        @table.rows = [["aaa", "bbb", "ccc"]]
        @table.render
        @table.column_width(2).should eq 3
        @table.rows = [["a", "b"]]
        @table.column_width(2).should eq 0
      end

      it "keeps Table#rows unchanged after render with title and headings" do
        @table.title = "Title"
        @table.headings = ["A", "B"]
        @table.rows = [[1, 2]]
        @table.render
        @table.rows.size.should eq 1
      end
    end

    it "should handle colspan inside heading" do
      @table.headings = ['one', { :value => 'two', :alignment => :center, :colspan => 2}]
      @table.rows = [['a', 1, 2], ['b', 3, 4], ['c', 3, 4]]
      @table.render.should eq <<-EOF.deindent
        +-----+-------+
        | one |  two  |
        +-----+---+---+
        | a   | 1 | 2 |
        | b   | 3 | 4 |
        | c   | 3 | 4 |
        +-----+---+---+
      EOF
    end

    it "should handle colspan inside cells" do
      @table.headings = ['one', 'two', 'three']
      @table.rows = [['a', 1, 2], ['b', 3, 4], [{:value => "joined", :colspan => 2,:alignment => :center}, 'c']]
      @table.render.should eq <<-EOF.deindent
        +-----+-----+-------+
        | one | two | three |
        +-----+-----+-------+
        | a   | 1   | 2     |
        | b   | 3   | 4     |
        |  joined   | c     |
        +-----------+-------+
      EOF
    end

    it "should handle colspan inside cells regardless of colspan position" do
      @table.headings = ['one', 'two', 'three']
      @table.rows = [['a', 1, 2], ['b', 3, 4], ['c', {:value => "joined", :colspan => 2,:alignment => :center}]]
      @table.render.should eq <<-EOF.deindent
        +-----+-----+-------+
        | one | two | three |
        +-----+-----+-------+
        | a   | 1   | 2     |
        | b   | 3   | 4     |
        | c   |   joined    |
        +-----+-------------+
      EOF
    end

    it "should handle overflowing colspans" do
      @table.headings = ['one', 'two', 'three']
      @table.rows = [['a', 1, 2], ['b', 3, 4], ['c', {:value => "joined that is very very long", :colspan => 2,:alignment => :center}]]
      @table.render.should eq <<-EOF.deindent
        +-----+---------------+---------------+
        | one | two           | three         |
        +-----+---------------+---------------+
        | a   | 1             | 2             |
        | b   | 3             | 4             |
        | c   | joined that is very very long |
        +-----+-------------------------------+
      EOF
    end

    it "should only increase column size for multi-column if it is unavoidable" do
      @table << [12345,2,3]
      @table << [{:value => 123456789, :colspan => 2}, 4]
      @table.render.should eq <<-EOF.deindent
        +-------+---+---+
        | 12345 | 2 | 3 |
        | 123456789 | 4 |
        +-----------+---+
      EOF
    end

    it "should handle extreme case with complex table layout" do
      @table << [1, 2, 33, 4]
      @table << [12345, {:value => 54321, :colspan => 2}, '']
      @table << [{:value => 123456789, :colspan => 2}, 4, '']
      @table << [{:value => 123, :colspan => 2}, {:value => 444444444, :colspan => 2}]
      @table << [{:value => 0, :colspan => 3}, '']
      @table.render.should eq <<-EOF.deindent
        +-------+---+-----+-----+
        | 1     | 2 | 33  | 4   |
        | 12345 | 54321   |     |
        | 123456789 | 4   |     |
        | 123       | 444444444 |
        | 0               |     |
        +-----------------+-----+
      EOF
    end

    it "should try to evenly divide contents over colspans" do
      @table << [1, 2, 3]
      @table << [4, {:value => 5555555, :colspan => 2}]
      @table << [{:value => 66666666 , :colspan => 2}, 777]
      @table << [{:value => 20202020202020202020, :colspan => 3}]
      @table.render.should eq <<-EOF.deindent
        +-------+-------+------+
        | 1     | 2     | 3    |
        | 4     | 5555555      |
        | 66666666      | 777  |
        | 20202020202020202020 |
        +----------------------+
      EOF
    end

    it "should handle colspan 1" do
      @table.headings = ['name', { :value => 'values', :colspan => 1}]
      @table.rows = [['a', 1], ['b', 4], ['c', 7]]
      @table.render.should eq <<-EOF.deindent
        +------+--------+
        | name | values |
        +------+--------+
        | a    | 1      |
        | b    | 4      |
        | c    | 7      |
        +------+--------+
      EOF
    end

    it "should handle big colspan" do
      @table.headings = ['name', { :value => 'values', :alignment => :right, :colspan => 3}]
      @table.headings = ['name', { :value => 'values', :colspan => 3}]
      @table.rows = [['a', 1, 2, 3], ['b', 4, 5, 6], ['c', 7, 8, 9]]

      @table.render.should eq <<-EOF.deindent
        +------+-----------+
        | name | values    |
        +------+---+---+---+
        | a    | 1 | 2 | 3 |
        | b    | 4 | 5 | 6 |
        | c    | 7 | 8 | 9 |
        +------+---+---+---+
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
        +--------+---------+--------------+----------+
        | name   |  Values | Other values | Column 3 |
        +--------+----+----+-------+------+-----+----+
        | row #1 | 0  | 1  | 2     | 3    | 4   | 5  |
        | row #2 | 6  | 7  | 8     | 9    | 10  | 11 |
        | row #3 | 12 | 13 | 14    | 15   | 16  | 17 |
        +--------+----+----+-------+------+-----+----+
      EOF
    end

    it "should render a table with only X cell borders" do
      @table.style = {:border_x => "-", :border_y => "", :border_i => ""}
      #@table.style.remove_verticals  # new methodology is to use remove_verticals method.

      @table.headings = ['name', { :value => 'values', :alignment => :right, :colspan => 3}]
      @table.headings = ['name', { :value => 'values', :colspan => 3}]
      @table.rows = [['a', 1, 2, 3], ['b', 4, 5, 6], ['c', 7, 8, 9]]
      @table.render.should eq <<-EOF.strip
---------------
 name  values
---------------
 a     1  2  3
 b     4  5  6
 c     7  8  9
---------------
      EOF
    end

    it "should render a table without cell borders" do
      @table.style = {:border_x => "", :border_y => "", :border_i => ""}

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
        +------+-----------+
        | name | values    |
        +------+---+---+---+
        | a    | 1 | 2 | 3 |
        +------+---+---+---+
        | b    | 4 | 5 | 6 |
        +------+---+---+---+
        | c    | 7 | 8 | 9 |
        +------+---+---+---+
      EOF
    end

    it "should render a table with fullwidth characters" do
      @table.headings = ['COL 1', 'ＣＯＬ ２', 'COL ３', 'ＣＯＬ４']
      @table << ['中文', 'にっぽんご', '한국어', 'ＡＢＣ']
      @table << ['Chinese','Japanese','Korean', '.......']
      @table.render.should eq <<-EOF.deindent
        +---------+------------+--------+----------+
        | COL 1   | ＣＯＬ ２  | COL ３ | ＣＯＬ４ |
        +---------+------------+--------+----------+
        | 中文    | にっぽんご | 한국어 | ＡＢＣ   |
        | Chinese | Japanese   | Korean | .......  |
        +---------+------------+--------+----------+
      EOF
    end

    it "should allow to not generate top border" do
      @table.style = { :border_top => false }
      @table.headings = ['name', 'value']
      @table.rows = [['a', 1], ['b', 2], ['c', 3]]
      @table.render.should eq <<-EOF.deindent
        | name | value |
        +------+-------+
        | a    | 1     |
        | b    | 2     |
        | c    | 3     |
        +------+-------+
      EOF
    end

    it "should allow to not generate bottom border" do
      @table.style = { :border_bottom => false }
      @table.headings = ['name', 'value']
      @table.rows = [['a', 1], ['b', 2], ['c', 3]]
      @table.render.should eq <<-EOF.deindent
        +------+-------+
        | name | value |
        +------+-------+
        | a    | 1     |
        | b    | 2     |
        | c    | 3     |
      EOF
    end

    it "should have the given width when side borders are hidden" do
      [[true, true], [false, true], [true, false], [false, false]].each do |left, right|
        [:ascii, :unicode, :markdown].each do |border|
          table = Table.new :rows => [['a', 'b'], ['c', 'd']]
          table.style = { :border => border, :width => 40, :border_left => left, :border_right => right, :alignment => :right, :padding_right => 0 }
          table.render.lines.map { |line| line.chomp.size }.uniq.should eq [40]
        end
      end
    end

    it "should allow a width with empty columns and no padding" do
      @table.style = { :width => 20, :padding_left => 0, :padding_right => 0 }
      @table.rows = [['a', '', '']]
      @table.render.lines.map { |line| line.chomp.size }.uniq.should eq [20]
    end

    it "should allow to not generate left and right border" do
      @table.style = { :border_left => false, :border_right => false }
      @table.headings = ['name', 'value']
      @table.rows = [['a', 1], ['b', 2], ['c', 3]]
      @table.render.should eq <<-EOF.chomp
------+-------
 name | value
------+-------
 a    | 1
 b    | 2
 c    | 3
------+-------
      EOF
    end

    it "create markdown compatible tables" do
      @table.style.border = :markdown # Terminal::Table::MarkdownBorder.new
      @table.headings = ['name', 'value']
      @table.rows = [['a', 1], ['b', 2], ['c', 3]]
      @table.render.should eq <<-EOF.deindent
| name | value |
|------|-------|
| a    | 1     |
| b    | 2     |
| c    | 3     |
      EOF
    end

    it "renders border: :none tables without implicit borders or separators" do
      @table.style.border = :none
      @table.title = 'Items'
      @table.headings = ['name', 'value']
      @table.rows = [['a', 1], ['b', 2]]
      @table.render.should eq "    Items\n name  value\n a     1\n b     2"
    end

    it "supports adding a separator via add_row(:separator)" do
      @table.add_row ['a', 1]
      @table.add_row :separator
      @table.add_row ['b', 2]
      @table.render.should eq <<-EOF.deindent
        +---+---+
        | a | 1 |
        +---+---+
        | b | 2 |
        +---+---+
      EOF
    end

    it "ignores headings = nil without clearing existing headings" do
      @table.headings = ['A', 'B']
      @table.headings = nil
      @table.rows = [[1, 2]]
      @table.render.should eq <<-EOF.deindent
        +---+---+
        | A | B |
        +---+---+
        | 1 | 2 |
        +---+---+
      EOF
    end

    it "handles nil and empty string cell values" do
      @table.rows = [[nil, '', 'x'], ['a', 'b', nil]]
      @table.render.should eq <<-EOF.deindent
        +---+---+---+
        |   |   | x |
        | a | b |   |
        +---+---+---+
      EOF
    end

    it "handles ragged rows with differing column counts" do
      @table.rows = [['a'], ['b', 'c', 'd']]
      @table.number_of_columns.should eq 3
      @table.column(0).should eq ['a', 'b']
      @table.column(2).should eq ['d']
      @table.render.should eq <<-EOF.deindent
        +-----------+
        | a |
        | b | c | d |
        +---+---+---+
      EOF
    end

    it "applies margin_left to every line of multiline cells" do
      @table.style = { :margin_left => '  ' }
      @table.rows = [["line1\nline2", "ok"]]
      @table.render.should eq [
        "  +-------+----+",
        "  | line1 | ok |",
        "  | line2 |    |",
        "  +-------+----+"
      ].join("\n")
    end

    it "handles multiline cells with colspan" do
      @table.rows = [
        [{ :value => "hello\nworld!", :colspan => 2, :alignment => :center }],
        ['a', 'b']
      ]
      @table.render.should eq <<-EOF.deindent
        +--------+
        | hello  |
        | world! |
        | a  | b |
        +----+---+
      EOF
    end

    it "distributes extra width across columns when style.width is set with colspans" do
      @table.style = { :width => 25 }
      @table.rows = [
        [{ :value => "span", :colspan => 2, :alignment => :center }, "end"],
        ["a", "b", "c"]
      ]
      lines = @table.render.split("\n")
      lines.each { |line| line.length.should eq 25 }
    end
    
  end
end

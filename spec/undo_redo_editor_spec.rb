# frozen_string_literal: true

RSpec.describe UndoRedoEditor do
  # ── Initialization ──

  describe "#initialize" do
    it "starts with an empty buffer by default" do
      editor = UndoRedoEditor.new
      expect(editor.text).to eq("")
    end

    it "accepts initial text" do
      editor = UndoRedoEditor.new(text: "hello")
      expect(editor.text).to eq("hello")
    end

    it "starts with empty undo and redo stacks" do
      editor = UndoRedoEditor.new(text: "hello")
      expect(editor.can_undo?).to be false
      expect(editor.can_redo?).to be false
    end
  end

  # ── Insert ──

  describe "#insert" do
    it "inserts text at the beginning" do
      editor = UndoRedoEditor.new
      editor.insert(0, "hello")
      expect(editor.text).to eq("hello")
    end

    it "inserts text at the end" do
      editor = UndoRedoEditor.new(text: "hello")
      editor.insert(5, " world")
      expect(editor.text).to eq("hello world")
    end

    it "inserts text in the middle" do
      editor = UndoRedoEditor.new(text: "hllo")
      editor.insert(1, "e")
      expect(editor.text).to eq("hello")
    end

    it "pushes an undo operation onto the stack" do
      editor = UndoRedoEditor.new
      editor.insert(0, "hello")
      expect(editor.can_undo?).to be true
      expect(editor.undo_count).to eq(1)
    end

    it "raises IndexError for out-of-bounds position" do
      editor = UndoRedoEditor.new(text: "hi")
      expect { editor.insert(-1, "x") }.to raise_error(IndexError)
      expect { editor.insert(3, "x") }.to raise_error(IndexError)
    end
  end

  # ── Delete ──

  describe "#delete" do
    it "deletes text from the beginning" do
      editor = UndoRedoEditor.new(text: "hello world")
      deleted = editor.delete(0, 6)
      expect(deleted).to eq("hello ")
      expect(editor.text).to eq("world")
    end

    it "deletes text from the end" do
      editor = UndoRedoEditor.new(text: "hello world")
      deleted = editor.delete(5, 6)
      expect(deleted).to eq(" world")
      expect(editor.text).to eq("hello")
    end

    it "deletes text from the middle" do
      editor = UndoRedoEditor.new(text: "hello beautiful world")
      deleted = editor.delete(5, 10)
      expect(deleted).to eq(" beautiful")
      expect(editor.text).to eq("hello world")
    end

    it "pushes an undo operation onto the stack" do
      editor = UndoRedoEditor.new(text: "hello")
      editor.delete(0, 3)
      expect(editor.can_undo?).to be true
      expect(editor.undo_count).to eq(1)
    end

    it "raises IndexError for out-of-bounds position" do
      editor = UndoRedoEditor.new(text: "hi")
      expect { editor.delete(-1, 1) }.to raise_error(IndexError)
      expect { editor.delete(3, 1) }.to raise_error(IndexError)
    end

    it "raises IndexError when range exceeds buffer" do
      editor = UndoRedoEditor.new(text: "hi")
      expect { editor.delete(0, 5) }.to raise_error(IndexError)
    end
  end

  # ── Undo ──

  describe "#undo" do
    it "undoes an insert (restores previous buffer)" do
      editor = UndoRedoEditor.new
      editor.insert(0, "hello")
      editor.undo
      expect(editor.text).to eq("")
    end

    it "undoes a delete (restores deleted text)" do
      editor = UndoRedoEditor.new(text: "hello world")
      editor.delete(5, 6)
      editor.undo
      expect(editor.text).to eq("hello world")
    end

    it "returns true when an operation was undone" do
      editor = UndoRedoEditor.new
      editor.insert(0, "hi")
      expect(editor.undo).to be true
    end

    it "returns false when undo stack is empty" do
      editor = UndoRedoEditor.new
      expect(editor.undo).to be false
    end

    it "undoes multiple operations in reverse order" do
      editor = UndoRedoEditor.new
      editor.insert(0, "hello")
      editor.insert(5, " world")
      editor.undo
      expect(editor.text).to eq("hello")
      editor.undo
      expect(editor.text).to eq("")
    end
  end

  # ── Redo ──

  describe "#redo" do
    it "redoes an undone insert" do
      editor = UndoRedoEditor.new
      editor.insert(0, "hello")
      editor.undo
      editor.redo
      expect(editor.text).to eq("hello")
    end

    it "redoes an undone delete" do
      editor = UndoRedoEditor.new(text: "hello world")
      editor.delete(5, 6)
      editor.undo
      editor.redo
      expect(editor.text).to eq("hello")
    end

    it "returns true when an operation was redone" do
      editor = UndoRedoEditor.new
      editor.insert(0, "hi")
      editor.undo
      expect(editor.redo).to be true
    end

    it "returns false when redo stack is empty" do
      editor = UndoRedoEditor.new
      expect(editor.redo).to be false
    end

    it "clears redo stack when a new edit is made" do
      editor = UndoRedoEditor.new
      editor.insert(0, "hello")
      editor.undo
      expect(editor.can_redo?).to be true
      editor.insert(0, "goodbye")
      expect(editor.can_redo?).to be false
    end
  end

  # ── Can Undo / Can Redo ──

  describe "#can_undo? and #can_redo?" do
    it "can_undo? is false initially and true after an edit" do
      editor = UndoRedoEditor.new
      expect(editor.can_undo?).to be false
      editor.insert(0, "x")
      expect(editor.can_undo?).to be true
    end

    it "can_redo? is true only after undo" do
      editor = UndoRedoEditor.new
      editor.insert(0, "x")
      expect(editor.can_redo?).to be false
      editor.undo
      expect(editor.can_redo?).to be true
    end
  end

  # ── Counts ──

  describe "#undo_count and #redo_count" do
    it "tracks undo and redo stack sizes" do
      editor = UndoRedoEditor.new
      expect(editor.undo_count).to eq(0)
      expect(editor.redo_count).to eq(0)

      editor.insert(0, "a")
      editor.insert(1, "b")
      expect(editor.undo_count).to eq(2)

      editor.undo
      expect(editor.undo_count).to eq(1)
      expect(editor.redo_count).to eq(1)

      editor.undo
      expect(editor.undo_count).to eq(0)
      expect(editor.redo_count).to eq(2)
    end
  end

  # ── Complex Sequences ──

  describe "complex undo/redo sequences" do
    it "handles interleaved inserts and deletes with undo/redo" do
      editor = UndoRedoEditor.new
      editor.insert(0, "hello world")   # "hello world"
      editor.delete(5, 6)               # "hello"
      editor.insert(5, "!")             # "hello!"

      editor.undo                        # undo insert "!" => "hello"
      expect(editor.text).to eq("hello")

      editor.undo                        # undo delete " world" => "hello world"
      expect(editor.text).to eq("hello world")

      editor.redo                        # redo delete " world" => "hello"
      expect(editor.text).to eq("hello")

      editor.redo                        # redo insert "!" => "hello!"
      expect(editor.text).to eq("hello!")
    end

    it "clears redo stack on new edit after undo" do
      editor = UndoRedoEditor.new
      editor.insert(0, "abc")
      editor.insert(3, "def")
      editor.undo                        # "abc"
      expect(editor.redo_count).to eq(1)

      editor.insert(3, "xyz")            # "abcxyz" — redo cleared
      expect(editor.redo_count).to eq(0)
      expect(editor.undo_count).to eq(2)
      expect(editor.text).to eq("abcxyz")
    end

    it "supports multiple full undo then full redo" do
      editor = UndoRedoEditor.new
      editor.insert(0, "a")
      editor.insert(1, "b")
      editor.insert(2, "c")

      3.times { editor.undo }
      expect(editor.text).to eq("")
      expect(editor.undo_count).to eq(0)
      expect(editor.redo_count).to eq(3)

      3.times { editor.redo }
      expect(editor.text).to eq("abc")
      expect(editor.undo_count).to eq(3)
      expect(editor.redo_count).to eq(0)
    end
  end
end

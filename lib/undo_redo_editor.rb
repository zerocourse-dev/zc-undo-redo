# frozen_string_literal: true

# Undo/Redo System
#
# Implement a text editor buffer with full undo/redo support using two stacks.
# Every edit (insert or delete) pushes its inverse operation onto the undo stack.
# Undo pops from the undo stack and pushes onto the redo stack.
# Any new edit clears the redo stack.
#
# Suggested implementation order:
# 1. initialize, text — get the buffer working
# 2. insert — insert text at a position, push inverse (delete) onto undo stack
# 3. delete — delete text at a position, push inverse (insert) onto undo stack
# 4. undo, can_undo?, undo_count — execute inverse operations
# 5. redo, can_redo?, redo_count — replay undone operations

class UndoRedoEditor
  # Creates a new editor with the given initial text.
  # Undo and redo stacks start empty.
  #
  # @param text [String] initial buffer content (default: "")
  #
  # @example
  #   editor = UndoRedoEditor.new                # buffer is ""
  #   editor = UndoRedoEditor.new(text: "hello")  # buffer is "hello"
  def initialize(text: "")
    raise NotImplementedError, "Implement initialize"
  end

  # Returns the current buffer content.
  #
  # @return [String] the text buffer
  def text
    raise NotImplementedError, "Implement text"
  end

  # Inserts text at the given position in the buffer.
  # Pushes the inverse operation (delete) onto the undo stack.
  # Clears the redo stack.
  #
  # @param position [Integer] the character index to insert at (0..buffer.length)
  # @param text [String] the text to insert
  # @return [String] the updated buffer
  # @raise [IndexError] if position is out of bounds
  #
  # @example
  #   editor = UndoRedoEditor.new
  #   editor.insert(0, "hello")  # buffer is "hello"
  #   editor.insert(5, " world") # buffer is "hello world"
  #   editor.insert(0, "Say: ")  # buffer is "Say: hello world"
  def insert(position, text)
    raise NotImplementedError, "Implement insert"
  end

  # Deletes `length` characters starting at `position` from the buffer.
  # Pushes the inverse operation (insert the deleted text) onto the undo stack.
  # Clears the redo stack.
  #
  # @param position [Integer] the starting character index
  # @param length [Integer] the number of characters to delete
  # @return [String] the deleted text
  # @raise [IndexError] if position or range is out of bounds
  #
  # @example
  #   editor = UndoRedoEditor.new(text: "hello world")
  #   editor.delete(5, 6)  # deletes " world", buffer is "hello"
  #   editor.delete(0, 3)  # deletes "hel", buffer is "lo"
  def delete(position, length)
    raise NotImplementedError, "Implement delete"
  end

  # Undoes the most recent edit by executing its inverse operation.
  # Moves the operation from the undo stack to the redo stack.
  #
  # @return [Boolean] true if an operation was undone, false if undo stack is empty
  #
  # @example
  #   editor = UndoRedoEditor.new
  #   editor.insert(0, "hello")
  #   editor.undo   # => true, buffer is ""
  #   editor.undo   # => false (nothing to undo)
  def undo
    raise NotImplementedError, "Implement undo"
  end

  # Redoes the most recently undone operation.
  # Moves the operation from the redo stack back to the undo stack.
  #
  # @return [Boolean] true if an operation was redone, false if redo stack is empty
  #
  # @example
  #   editor = UndoRedoEditor.new
  #   editor.insert(0, "hello")
  #   editor.undo   # buffer is ""
  #   editor.redo   # => true, buffer is "hello"
  #   editor.redo   # => false (nothing to redo)
  def redo
    raise NotImplementedError, "Implement redo"
  end

  # Returns true if there are operations that can be undone.
  #
  # @return [Boolean]
  def can_undo?
    raise NotImplementedError, "Implement can_undo?"
  end

  # Returns true if there are operations that can be redone.
  #
  # @return [Boolean]
  def can_redo?
    raise NotImplementedError, "Implement can_redo?"
  end

  # Returns the number of operations on the undo stack.
  #
  # @return [Integer]
  def undo_count
    raise NotImplementedError, "Implement undo_count"
  end

  # Returns the number of operations on the redo stack.
  #
  # @return [Integer]
  def redo_count
    raise NotImplementedError, "Implement redo_count"
  end
end

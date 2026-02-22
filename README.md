# Undo/Redo System

A ZeroCourse project for Course 2.1: Linear Data Structures (Week 3).

## What You'll Build

Implement an `UndoRedoEditor` class — a text buffer with full undo/redo support using two stacks. Every edit (insert or delete) pushes its inverse operation onto the undo stack. Undo executes the inverse and moves it to the redo stack. Any new edit clears the redo stack. This is the classic two-stack undo/redo pattern used in text editors, drawing apps, and version control.

| Method | Description |
|--------|-------------|
| `initialize(text: "")` | Create editor with initial text, empty stacks |
| `text` | Return current buffer content |
| `insert(position, text)` | Insert text at position, push inverse to undo stack |
| `delete(position, length)` | Delete range, push inverse to undo stack |
| `undo` | Execute inverse from undo stack, return true/false |
| `redo` | Replay from redo stack, return true/false |
| `can_undo?` | True if undo stack is not empty |
| `can_redo?` | True if redo stack is not empty |
| `undo_count` | Number of operations on undo stack |
| `redo_count` | Number of operations on redo stack |

## Getting Started

1. Install dependencies:
   ```bash
   bundle install
   ```

2. Run the tests (they will all fail initially):
   ```bash
   bundle exec rspec
   ```

3. Open `lib/undo_redo_editor.rb` and implement each method.

4. Run the tests again to check your progress.

## Tips

- Start with `initialize` and `text` — just get the buffer working.
- The key insight: `insert`'s inverse is `delete`, and `delete`'s inverse is `insert`. Store these inverse operations as data on the undo stack.
- For `insert(pos, text)`: push `[:delete, pos, text.length]` onto the undo stack.
- For `delete(pos, len)`: save the deleted text, then push `[:insert, pos, deleted_text]` onto the undo stack.
- `undo` pops from the undo stack, executes the inverse, and pushes the *re-inverse* onto the redo stack.
- Every new `insert` or `delete` must clear the redo stack — you can't redo after making a new edit.

## Running Tests

```bash
bundle exec rspec                        # Run all tests
bundle exec rspec --format doc           # Verbose output
bundle exec rspec spec/ -e "undo"        # Run only undo tests
```

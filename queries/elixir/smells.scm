; Code smells: each clause of a `def` is a function, with its name, each
; of its parameters, and its `do` block as its body, when it has one;
; and what is no code on a code line, a literal or a comment.
((call
  target: (identifier) @_def
  (arguments
    [(call target: (identifier) @name)
     (identifier) @name
     (binary_operator left: [(call target: (identifier) @name) (identifier) @name])])) @function
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop"))

((call
  target: (identifier) @_def
  (arguments
    [(call target: (identifier) (arguments (_) @param))
     (binary_operator left: (call target: (identifier) (arguments (_) @param)))]))
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop"))

((call
  target: (identifier) @_def
  (do_block) @body)
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop"))

; A `quote` is code for the caller to compile: it counts in no function
; around it, and each `def` inside it is a function of its own.
((call target: (identifier) @_quote) @scope
  (#eq? @_quote "quote"))

[(string) (charlist) (sigil) (char)] @literal

; A quoted atom (`:"411"`) is a literal, with what it interpolates, as a
; string is. Of a quoted key (`"max size": 3`) the text and what it
; interpolates are: its quotes and colon stay, so that it still names its
; value.
(quoted_atom) @literal

(quoted_keyword [(quoted_content) (interpolation)] @literal)

(comment) @comment

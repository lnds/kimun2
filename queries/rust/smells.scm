; Code smells: a function with its name, each of its parameters, and its
; body, a block whose first and last lines open and close it; and what
; is no code on a code line, a literal or a comment. A function without
; a body (a trait's signature) is none.
(function_item name: (identifier) @name) @function

(function_item
  parameters: (parameters [(parameter) (self_parameter) (variadic_parameter)] @param))

(function_item body: (block) @body)

[(string_literal) (raw_string_literal) (char_literal)] @literal

[(line_comment) (block_comment)] @comment

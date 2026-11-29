; Code smells: a function with its name, each of its parameters, and its
; body: a block, whose first and last lines open and close it, or what
; follows `=` (`open`); and what is no code on a code line, a literal or
; a comment.
(function_declaration name: (lower_identifier) @name) @function

(function_declaration parameters: (parameters (parameter) @param))

(function_declaration body: "=" @open)

(function_declaration body: [(block) (case_block)] @body)

; An `extern` function with a body is one kaikai exports; without one it
; declares a foreign function, and is none.
(extern_declaration name: (lower_identifier) @name body: (_)) @function

(extern_declaration parameters: (parameters (parameter) @param) body: (_))

(extern_declaration body: "=" @open)

(extern_declaration body: (block) @body)

[(string_literal) (triple_string_literal) (char_literal)] @literal

(line_comment) @comment

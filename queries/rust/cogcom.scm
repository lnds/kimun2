; Cognitive complexity, as km counts it; the functions come from the
; `cycom` query.
;   @structural   +1 plus the nesting around it
;   @hybrid       +1, in place of a @structural on the same node
;   @fundamental  +1
;   @nest         what lies inside is one level deeper
;   @operator     a boolean operator: +1 where a sequence starts or changes
;   @sequence     an expression whose operators read as one sequence; one
;                 that is an operand of another goes on with it
;   @group        parentheses, through which an operand's sequence goes on
;   @negation     a negation of parentheses, which the sequence goes through

(if_expression "if" @structural consequence: (block) @nest)

(else_clause (if_expression "if" @hybrid))

(else_clause "else" @fundamental (block) @nest)

(let_declaration "else" @fundamental alternative: (block) @nest)

(while_expression "while" @structural body: (block) @nest)

(for_expression "for" @structural body: (block) @nest)

(loop_expression "loop" @structural body: (block) @nest)

(match_expression "match" @structural body: (match_block) @nest)

; A guard is a condition of the arm; the arm's body is no deeper.
(match_pattern "if" @structural)

; Only a closure whose body is a block nests it.
(closure_expression body: (block) @nest)

; An anonymous token matched as a field's alternatives is slow: operators
; are read with a wildcard and a predicate.
((binary_expression operator: _ @operator) @sequence
  (#any-of? @operator "&&" "||"))

(let_chain "&&" @operator)

(let_chain) @sequence

(parenthesized_expression) @group

(unary_expression "!" (parenthesized_expression)) @negation

; Macro arguments and bodies are tokens, with no tree: a keyword's block
; is the next brace among the tokens around it, as km reads it. Some
; keywords are tokens there, others identifiers.
; A sequence runs through the parentheses of the tokens and ends at a
; brace, a comma or a semicolon.
;   @tokens       a run of macro tokens
;   @opens        a keyword whose block is the next @brace of its @tokens
;   @brace        a brace among macro tokens
;   @separator    ends the sequence of operators it is in
[(token_tree) (token_repetition)] @tokens

(macro_invocation (token_tree) @sequence)

(macro_rule right: (token_tree) @sequence)

(token_tree . "{") @brace @sequence

(token_tree ["," ";"] @separator)

(token_repetition ["," ";"] @separator)

(token_tree ["if" "while" "for" "loop" "match"] @structural @opens)

(token_repetition ["if" "while" "for" "loop" "match"] @structural @opens)

((token_tree (identifier) @structural @opens)
  (#any-of? @structural "if" "while" "for" "loop" "match"))

((token_repetition (identifier) @structural @opens)
  (#any-of? @structural "if" "while" "for" "loop" "match"))

; An `else` before a block; one before an `if` makes it a hybrid.
((token_tree (identifier) @fundamental @opens . (token_tree))
  (#eq? @fundamental "else"))

((token_repetition (identifier) @fundamental @opens . (token_tree))
  (#eq? @fundamental "else"))

((token_tree (identifier) @_else . "if" @hybrid)
  (#eq? @_else "else"))

((token_repetition (identifier) @_else . "if" @hybrid)
  (#eq? @_else "else"))

; The block of a closure among macro tokens follows its last bar.
(token_tree "|" . (token_tree . "{") @nest)

(token_repetition "|" . (token_tree . "{") @nest)

(token_tree ["&&" "||"] @operator)

(token_repetition ["&&" "||"] @operator)

; A repetition that a boolean operator separates expands to a sequence.
(token_repetition
  ((repetition_separator) @operator (#any-of? @operator "&&" "||")))

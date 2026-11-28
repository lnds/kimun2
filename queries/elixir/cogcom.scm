; Cognitive complexity, as km counts it; the functions come from the
; `cycom` query.
;   @structural   +1 plus the nesting around it
;   @clause       +1 plus the nesting outside the block it ends
;   @fundamental  +1
;   @nest         what lies inside is one level deeper
;   @operator     a boolean operator: +1 where a sequence starts or changes
;   @sequence     an expression whose operators read as one sequence; one
;                 that is an operand of another goes on with it
;   @group        parentheses, through which an operand's sequence goes on
;   @negation     a negation of parentheses, which the sequence goes through
;   @head         a function's head: nothing in it counts
; A child anonymous token under binary_operator is slow to match in this
; grammar: operators are read with a wildcard and a predicate.

((call target: (identifier) @structural)
  (#any-of? @structural "if" "unless" "cond" "case" "with" "receive" "for"))

; A `rescue` counts at the nesting of the call whose block it ends.
(rescue_block) @clause

(else_block "else" @fundamental)

; A block passed to a call nests, but a function's own body.
((call target: (identifier) @_def (do_block) @nest)
  (#not-any-of? @_def "def" "defp" "defmacro" "defmacrop"))

(call target: (dot) (do_block) @nest)

(anonymous_function) @nest

((call target: (identifier) @_def (arguments . (_) @head))
  (#any-of? @_def "def" "defp" "defmacro" "defmacrop"))

((binary_operator operator: _ @operator) @sequence
  (#any-of? @operator "and" "or" "&&" "||"))

(block) @group

(unary_operator operand: (block)) @negation

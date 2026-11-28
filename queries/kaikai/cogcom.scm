; Cognitive complexity, as km counts it; the functions come from the
; `cycom` query.
;   @structural   +1 plus the nesting around it
;   @fundamental  +1
;   @nest         what lies inside is one level deeper
;   @operator     a boolean operator: +1 where a sequence starts or changes
;   @sequence     an expression whose operators read as one sequence; one
;                 that is an operand of another goes on with it
;   @group        parentheses, through which an operand's sequence goes on
;   @negation     a negation of parentheses, which the sequence goes through
; An `else if` is an `else` and an `if`. A lambda does not nest.

(if_expression "if" @structural then: (block) @nest)

(if_expression "else" @fundamental)

(if_expression else: (block) @nest)

(match_expression "match" @structural) @nest

; A guard is a condition of the arm; the arm's body is no deeper.
(match_arm "if" @structural)

(case_arm "case" @structural)

(case_arm "when" @structural)

(case_arm body: (block) @nest)

(handle_expression "handle" @structural body: (block) @nest)

(logical_expression operator: _ @operator) @sequence

(coalesce_expression operator: _ @operator) @sequence

(parenthesized_expression) @group

(not_expression (parenthesized_expression)) @negation

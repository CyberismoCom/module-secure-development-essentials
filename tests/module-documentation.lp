%* Assertion tests for the owner and the classification of the module
documentation (secdeva/calculations/moduleDocumentation)

Run from the project root:

    cyberismo calc run tests/module-documentation.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are the cards of the documentation tree "Secure development
essentials module" and the card "PE4 Archived threat model without a
classification" in the test content.
*%

% The documentation tree has cards
secdeva_test_docFailure("documentation", "the documentation tree has no cards") :-
    not secdeva_documentationCard(_).

% No card of the documentation tree fails a policy check
secdeva_test_docFailure(Title, Check) :-
    secdeva_documentationCard(Card),
    field(Card, "title", Title),
    base_policyCheckFailure(Card, _, Check, _).

% A card of the documentation tree that has the field gets a value
secdeva_test_docFailure(Title, Field) :-
    secdeva_documentationCard(Card),
    field(Card, "title", Title),
    base_projectCardType(Card, CardType),
    secdeva_inheritedDocumentationField(Field),
    customField(CardType, Field),
    not field(Card, Field, _).

% A card of the documentation tree has one value of each field
secdeva_test_docFailure(Title, Field) :-
    secdeva_documentationCard(Card),
    field(Card, "title", Title),
    secdeva_inheritedDocumentationField(Field),
    field(Card, Field, Value1),
    field(Card, Field, Value2),
    Value1 != Value2.

% The rule does not reach the test content: the fixture still fails
secdeva_test_docFailure("PE4", "the fixture gets a classification") :-
    field(Card, "title", "PE4 Archived threat model without a classification"),
    not base_policyCheckFailure(Card, _, "Classification is a required field", _).

result((Subject, Reason)) :- secdeva_test_docFailure(Subject, Reason).

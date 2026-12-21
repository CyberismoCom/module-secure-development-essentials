%* Assertion tests for the policy check "Requirement review differs from the
register" (secdeva/calculations/securityRequirement)

Run from the project root:

    cyberismo calc run tests/requirement-review-setting.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are under "Test content" > "Testing - requirement review setting".
The security requirement register of that project has "Four roles" as its
"Requirement review". The identifiers of the fixtures start with
secdeva_test_review_.
*%

% secdeva_test_expectReview(Identifier, Setting, Check): the fixture has the
% review setting Setting, and the policy check fails ("fails") or does not
% fail ("passes")
secdeva_test_expectReview("secdeva_test_review_in-register", "fourRoles", "passes").
secdeva_test_expectReview("secdeva_test_review_outside", "notInUse", "fails").
secdeva_test_expectReview("secdeva_test_review_outside-override", "notInUse", "passes").
secdeva_test_expectReview("secdeva_test_review_below-override", "notInUse", "passes").

secdeva_test_reviewCard(Id, Card) :-
    secdeva_test_expectReview(Id, _, _),
    field(Card, "base/fieldTypes/identifier", Id).

secdeva_test_reviewCheckFails(Id) :-
    secdeva_test_reviewCard(Id, Card),
    base_policyCheckFailure(Card, _, "Requirement review differs from the register", _).

secdeva_test_failure(Id, "fixture missing") :-
    secdeva_test_expectReview(Id, _, _),
    not secdeva_test_reviewCard(Id, _).

secdeva_test_failure(Id, @concatenate("review setting is not ", Expected)) :-
    secdeva_test_expectReview(Id, Expected, _),
    secdeva_test_reviewCard(Id, Card),
    not field(Card, "ismsa/fieldTypes/requirementReview", Expected).

secdeva_test_failure(Id, "the policy check does not fail") :-
    secdeva_test_expectReview(Id, _, "fails"),
    not secdeva_test_reviewCheckFails(Id).

secdeva_test_failure(Id, "the policy check fails") :-
    secdeva_test_expectReview(Id, _, "passes"),
    secdeva_test_reviewCheckFails(Id).

% Every fixture is a member of the register, also outside it
secdeva_test_failure(Id, "not listed in the register") :-
    secdeva_test_reviewCard(Id, Card),
    not secdeva_registerMember(Card, _).

result((Subject, Reason)) :- secdeva_test_failure(Subject, Reason).

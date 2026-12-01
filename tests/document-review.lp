%* Assertion tests for the document control of threat models and technology
assessments. secdeva/calculations/threatModel and secdeva/calculations/technology
register both card types with base_controlledDocumentCardType, so the rules
come from base/calculations/documentControl. The tests check that the rules
apply to both card types.

Run from the project root:

    cyberismo calc run tests/document-review.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are under "Test content" > "Document review tests". A fixture
"secdeva_test_tm_X" is a threat model, and "secdeva_test_tech_X" is a
technology assessment. The fixtures use fixed dates and a review period of
36500 days, so that the results do not change over time.
*%

% Policy checks: secdeva_test_expectPolicy(Identifier, Title).
% A fixture must have each expected policy check, and no other one.
% Without a review task, only "Review task missing" fails. "Review has expired"
% and "Failing policy checks in a review task" need a review task.
secdeva_test_expectPolicy("secdeva_test_tm_approved_no_reviews", "Review task missing").
secdeva_test_expectPolicy("secdeva_test_tech_approved_no_reviews", "Review task missing").
% With only open reviews, "Review has expired" does not fail.
secdeva_test_expectPolicy("secdeva_test_tm_open_review", "Review task not completed").
secdeva_test_expectPolicy("secdeva_test_tech_open_review", "Review task not completed").
secdeva_test_expectPolicy("secdeva_test_tm_review_expired", "Review has expired").

% Fixtures without policy checks: secdeva_test_expectNoPolicy(Identifier).
secdeva_test_expectNoPolicy("secdeva_test_tm_no_reviews").
secdeva_test_expectNoPolicy("secdeva_test_tm_ready").
secdeva_test_expectNoPolicy("secdeva_test_tm_current").
secdeva_test_expectNoPolicy("secdeva_test_tech_no_reviews").
secdeva_test_expectNoPolicy("secdeva_test_tech_ready").
secdeva_test_expectNoPolicy("secdeva_test_tech_current").
secdeva_test_expectNoPolicy("secdeva_test_tm_reopened").
secdeva_test_expectNoPolicy("secdeva_test_tech_reopened").

% Denied transitions: secdeva_test_expectDenied(Identifier, Transition, Message),
% secdeva_test_expectNotDenied(Identifier, Transition, Message), and
% secdeva_test_expectAllowed(Identifier, Transition).
% A document without review tasks cannot be approved, and the message says why.
secdeva_test_expectDenied("secdeva_test_tm_no_reviews", "Approve", "Add a review task before approving").
secdeva_test_expectNotDenied("secdeva_test_tm_no_reviews", "Approve", "Fix the policy failures of the review tasks before approving").
secdeva_test_expectDenied("secdeva_test_tech_no_reviews", "Approve", "Add a review task before approving").
secdeva_test_expectNotDenied("secdeva_test_tech_no_reviews", "Approve", "Fix the policy failures of the review tasks before approving").
secdeva_test_expectAllowed("secdeva_test_tm_ready", "Approve").
secdeva_test_expectAllowed("secdeva_test_tech_ready", "Approve").
% A reopened draft needs a review that was closed after the reopen.
secdeva_test_expectDenied("secdeva_test_tm_reopened", "Approve", "Complete a new review after reopening the document").
secdeva_test_expectDenied("secdeva_test_tech_reopened", "Approve", "Complete a new review after reopening the document").

% Editing: secdeva_test_expectEditDenied(Identifier, Message) for the content,
% and secdeva_test_expectFieldEditDenied(Identifier, Field, Message).
% Approved documents lock their content and fields, also the approval date.
secdeva_test_expectEditDenied("secdeva_test_tm_current", "You cannot edit approved documents").
secdeva_test_expectEditDenied("secdeva_test_tech_current", "You cannot edit approved documents").
secdeva_test_expectFieldEditDenied("secdeva_test_tm_current", "base/fieldTypes/owner", "You cannot edit approved documents").
secdeva_test_expectFieldEditDenied("secdeva_test_tech_current", "base/fieldTypes/owner", "You cannot edit approved documents").
secdeva_test_expectFieldEditDenied("secdeva_test_tm_current", "base/fieldTypes/approvalDate", "You cannot edit the approval date").
secdeva_test_expectFieldEditDenied("secdeva_test_tech_current", "base/fieldTypes/approvalDate", "You cannot edit the approval date").

% Fields that a transition sets: secdeva_test_expectSetsField(Identifier,
% Transition, Field).
secdeva_test_expectSetsField("secdeva_test_tm_ready", "Approve", "base/fieldTypes/approvalDate").
secdeva_test_expectSetsField("secdeva_test_tech_ready", "Approve", "base/fieldTypes/approvalDate").

% Bind the expectations to the fixture cards

secdeva_test_page(Page) :-
    projectCard(Page),
    field(Page, "title", "Document review tests").

secdeva_test_fixture(Id, Card) :-
    secdeva_test_page(Page),
    ancestor(Card, Page),
    projectCard(Card),
    field(Card, "base/fieldTypes/identifier", Id).

secdeva_test_expected(Id) :- secdeva_test_expectPolicy(Id, _).
secdeva_test_expected(Id) :- secdeva_test_expectNoPolicy(Id).
secdeva_test_expected(Id) :- secdeva_test_expectDenied(Id, _, _).
secdeva_test_expected(Id) :- secdeva_test_expectNotDenied(Id, _, _).
secdeva_test_expected(Id) :- secdeva_test_expectAllowed(Id, _).
secdeva_test_expected(Id) :- secdeva_test_expectEditDenied(Id, _).
secdeva_test_expected(Id) :- secdeva_test_expectFieldEditDenied(Id, _, _).
secdeva_test_expected(Id) :- secdeva_test_expectSetsField(Id, _, _).

% Assertions

secdeva_test_failure(Id, "missing") :-
    secdeva_test_expected(Id),
    not secdeva_test_fixture(Id, _).

secdeva_test_failure(Id, @concatenate("policy check missing: ", Title)) :-
    secdeva_test_expectPolicy(Id, Title),
    secdeva_test_fixture(Id, Card),
    not base_policyCheckFailure(Card, _, Title, _).

secdeva_test_failure(Id, @concatenate("unexpected policy check: ", Title)) :-
    secdeva_test_fixture(Id, Card),
    base_policyCheckFailure(Card, _, Title, _),
    not secdeva_test_expectPolicy(Id, Title).

secdeva_test_failure(Id, @concatenate("not denied: ", Message)) :-
    secdeva_test_expectDenied(Id, Transition, Message),
    secdeva_test_fixture(Id, Card),
    not transitionDenied(Card, Transition, Message).

secdeva_test_failure(Id, @concatenate("denied: ", Message)) :-
    secdeva_test_expectNotDenied(Id, Transition, Message),
    secdeva_test_fixture(Id, Card),
    transitionDenied(Card, Transition, Message).

secdeva_test_failure(Id, @concatenate("denied: ", Message)) :-
    secdeva_test_expectAllowed(Id, Transition),
    secdeva_test_fixture(Id, Card),
    transitionDenied(Card, Transition, Message).

secdeva_test_failure(Id, "editing not denied") :-
    secdeva_test_expectEditDenied(Id, Message),
    secdeva_test_fixture(Id, Card),
    not editingContentDenied(Card, Message).

secdeva_test_failure(Id, @concatenate("field editing not denied: ", Field)) :-
    secdeva_test_expectFieldEditDenied(Id, Field, Message),
    secdeva_test_fixture(Id, Card),
    not editingFieldDenied(Card, Field, Message).

secdeva_test_failure(Id, @concatenate("field not set: ", Field)) :-
    secdeva_test_expectSetsField(Id, Transition, Field),
    secdeva_test_fixture(Id, Card),
    not onTransitionSetField(Card, Transition, Card, Field, _).

result((Subject, Reason)) :- secdeva_test_failure(Subject, Reason).

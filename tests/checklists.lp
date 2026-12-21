%* Assertion tests for the checklists of secdeva

Run from the project root:

    cyberismo calc run tests/checklists.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are under "Test content" > "Checklist tests". The tests find them
by title.

The tests cover:
- the identifiers of the checklist items in the templates,
- the rule that a technology assessment needs an answered checklist before
  approval (secdeva/calculations/technology),
- the cryptography use cases, which are checklist items of the document about
  the use of cryptography, and the rules that deny "Approve" until the use
  cases are complete (secdeva/calculations/cryptography). The use cases of an
  archived document are not checked. The use cases of an approved or archived
  document are locked. A draft shows a notification when a use case changed
  after the last review.
*%

secdeva_test_card(Title, Card) :-
    field(Card, "title", Title),
    projectCard(Card).

% Identifiers of the checklist items in the templates
%
% Each checklist item of a review or technology template has an identifier, and
% the identifiers of the items of one card are different.

secdeva_test_templateItem(Item, Parent) :-
    field(Item, "cardType", "base/cardTypes/checklistItem"),
    not projectCard(Item),
    parent(Item, Parent),
    field(Parent, "cardType", "base/cardTypes/review").

secdeva_test_templateItem(Item, Parent) :-
    field(Item, "cardType", "base/cardTypes/checklistItem"),
    not projectCard(Item),
    parent(Item, Parent),
    field(Parent, "cardType", "secdeva/cardTypes/technology").

secdeva_test_failure(Item, "template checklist item without an identifier") :-
    secdeva_test_templateItem(Item, _),
    not field(Item, "base/fieldTypes/identifier", _).

secdeva_test_failure(Item, "two checklist items of one card have the same identifier") :-
    secdeva_test_templateItem(Item, Parent),
    secdeva_test_templateItem(Other, Parent),
    Item != Other,
    field(Item, "base/fieldTypes/identifier", Id),
    field(Other, "base/fieldTypes/identifier", Id).

secdeva_test_failure("templates", "no template checklist items found") :-
    not secdeva_test_templateItem(_, _).

% Technology assessments
%
% secdeva_test_expectApproveDenied(Title, Expected): whether "Approve" is denied
% because the checklist is not answered.
% secdeva_test_expectUnanswered(Title, Expected): whether the card has the
% policy check failure "Unanswered checks in an approved technology assessment".

secdeva_test_expectApproveDenied("CHK1 Technology with open checks", "yes").
secdeva_test_expectApproveDenied("CHK2 Technology with all checks answered and a deviation", "no").
secdeva_test_expectApproveDenied("CHK3 Approved technology with an open check", "yes").

secdeva_test_expectUnanswered("CHK1 Technology with open checks", "no").
secdeva_test_expectUnanswered("CHK2 Technology with all checks answered and a deviation", "no").
secdeva_test_expectUnanswered("CHK3 Approved technology with an open check", "yes").

% The number of items of a checklist that need a comment and have none: an
% answered item that is not complete.
secdeva_test_commentMissingCount(Checklist, Count) :-
    base_checklist(Checklist),
    Count = #count {
        Item : base_checklistItem(Item, Checklist),
               not base_checklistItemResult(Item, "open"),
               not base_checklistItemComplete(Item)
    }.

secdeva_test_approveDenied(Card) :-
    base_projectCardType(Card, "secdeva/cardTypes/technology"),
    base_checklistItemCount(Card, "open", Open),
    secdeva_test_commentMissingCount(Card, Missing),
    transitionDenied(Card, "Approve", Message),
    Message = @concatenate(
        "Answer all checks of the checklist before approving: ",
        Open, " open, ", Missing, " comment(s) missing.").

secdeva_test_unanswered(Card) :-
    base_policyCheckFailure(Card, _, "Unanswered checks in an approved technology assessment", _).

secdeva_test_failure(Title, "fixture not found") :-
    secdeva_test_expectApproveDenied(Title, _),
    not secdeva_test_card(Title, _).

secdeva_test_failure(Title, "Approve is not denied") :-
    secdeva_test_expectApproveDenied(Title, "yes"),
    secdeva_test_card(Title, Card),
    not secdeva_test_approveDenied(Card).

secdeva_test_failure(Title, "Approve is denied") :-
    secdeva_test_expectApproveDenied(Title, "no"),
    secdeva_test_card(Title, Card),
    secdeva_test_approveDenied(Card).

secdeva_test_failure(Title, "unanswered checks failure missing") :-
    secdeva_test_expectUnanswered(Title, "yes"),
    secdeva_test_card(Title, Card),
    not secdeva_test_unanswered(Card).

secdeva_test_failure(Title, "unexpected unanswered checks failure") :-
    secdeva_test_expectUnanswered(Title, "no"),
    secdeva_test_card(Title, Card),
    secdeva_test_unanswered(Card).

% Cryptography use cases
%
% The document about the use of cryptography (a controlled document) has the
% use cases as checklist items.
% secdeva_test_expectDocument(Title, Complete, ApproveDenied, ApprovedFailure):
% whether the checklist of the document is complete, whether "Approve" is
% denied, and whether the document has the failure "Incomplete use cases in an
% approved document".

secdeva_test_expectDocument("CHK4 Cryptography document with an open use case", "no", "yes", "no").
secdeva_test_expectDocument("CHK5 Cryptography document with a use case that is OK without details", "yes", "yes", "no").
secdeva_test_expectDocument("CHK6 Cryptography document with a use case that is OK with details", "yes", "no", "no").
secdeva_test_expectDocument("CHK7 Approved cryptography document with an open use case", "no", "yes", "yes").

secdeva_test_useCase(Document, Item) :-
    secdeva_test_expectDocument(Title, _, _, _),
    secdeva_test_card(Title, Document),
    parent(Item, Document),
    base_projectCardType(Item, "secdeva/cardTypes/cryptographyUseCase").

secdeva_test_useCaseApproveDenied(Document) :-
    transitionDenied(Document, "Approve", Message),
    Message = @concatenate("Complete the use cases before approving: ",
        Open, " open, ", Missing, " comment(s) missing, ",
        Details, " use case(s) with missing details."),
    base_checklistItemCount(Document, "open", Open),
    secdeva_test_commentMissingCount(Document, Missing),
    secdeva_cryptographyDetailsMissingCount(Document, Details).

secdeva_test_failure(Title, "fixture not found") :-
    secdeva_test_expectDocument(Title, _, _, _),
    not secdeva_test_card(Title, _).

secdeva_test_failure(Title, "the document has no use case") :-
    secdeva_test_expectDocument(Title, _, _, _),
    secdeva_test_card(Title, Document),
    not secdeva_test_useCase(Document, _).

secdeva_test_failure(Title, "use case is not a checklist item of the document") :-
    secdeva_test_expectDocument(Title, _, _, _),
    secdeva_test_card(Title, Document),
    secdeva_test_useCase(Document, Item),
    not base_checklistItem(Item, Document).

secdeva_test_failure(Title, "use case is not hidden in the tree") :-
    secdeva_test_expectDocument(Title, _, _, _),
    secdeva_test_card(Title, Document),
    secdeva_test_useCase(Document, Item),
    not hiddenInTreeView(Item).

secdeva_test_failure(Title, "checklist is not complete") :-
    secdeva_test_expectDocument(Title, "yes", _, _),
    secdeva_test_card(Title, Document),
    not base_checklistComplete(Document).

secdeva_test_failure(Title, "checklist is complete") :-
    secdeva_test_expectDocument(Title, "no", _, _),
    secdeva_test_card(Title, Document),
    base_checklistComplete(Document).

secdeva_test_failure(Title, "Approve is not denied for the use cases") :-
    secdeva_test_expectDocument(Title, _, "yes", _),
    secdeva_test_card(Title, Document),
    not secdeva_test_useCaseApproveDenied(Document).

secdeva_test_failure(Title, "Approve is denied for the use cases") :-
    secdeva_test_expectDocument(Title, _, "no", _),
    secdeva_test_card(Title, Document),
    secdeva_test_useCaseApproveDenied(Document).

secdeva_test_failure(Title, "approved document failure missing") :-
    secdeva_test_expectDocument(Title, _, _, "yes"),
    secdeva_test_card(Title, Document),
    not base_policyCheckFailure(Document, "Cryptography", "Incomplete use cases in an approved document", _).

secdeva_test_failure(Title, "unexpected approved document failure") :-
    secdeva_test_expectDocument(Title, _, _, "no"),
    secdeva_test_card(Title, Document),
    base_policyCheckFailure(Document, "Cryptography", "Incomplete use cases in an approved document", _).

% Details of a use case with the result OK: five required fields are missing in
% CHK5, and none in CHK6. The document shows the failures of its use cases.

secdeva_test_detailFailure(Item, Title) :-
    base_policyCheckFailure(Item, "Cryptography", Title, _),
    base_projectCardType(Item, "secdeva/cardTypes/cryptographyUseCase").

secdeva_test_failure("CHK5", "expected 5 missing details on the use case") :-
    secdeva_test_card("CHK5 Cryptography document with a use case that is OK without details", Document),
    secdeva_test_useCase(Document, Item),
    not 5 #count { Title : secdeva_test_detailFailure(Item, Title) } 5.

secdeva_test_failure("CHK5", "the document does not show the failures of the use case") :-
    secdeva_test_card("CHK5 Cryptography document with a use case that is OK without details", Document),
    not base_policyCheckFailure(Document, "Cryptography", "Key length is a required field", _).

secdeva_test_failure("CHK6", "unexpected failures on the use case") :-
    secdeva_test_card("CHK6 Cryptography document with a use case that is OK with details", Document),
    secdeva_test_useCase(Document, Item),
    base_policyCheckFailure(Item, _, _, _).

% An archived document: its use cases are not checklist items, so the use
% case and the document have no failures about the use cases. The use case of CHK8 has the result Deviation without a comment
% and without details. In a document that is not archived, it has six
% failures.

secdeva_test_archivedUseCase(Document, Item) :-
    secdeva_test_card("CHK8 Archived cryptography document with a deviation without a comment and details", Document),
    parent(Item, Document),
    base_projectCardType(Item, "secdeva/cardTypes/cryptographyUseCase").

secdeva_test_failure("CHK8", "fixture not found") :-
    not secdeva_test_card("CHK8 Archived cryptography document with a deviation without a comment and details", _).

secdeva_test_failure("CHK8", "the document is not archived") :-
    secdeva_test_card("CHK8 Archived cryptography document with a deviation without a comment and details", Document),
    not field(Document, "workflowState", "Archived").

secdeva_test_failure("CHK8", "the fixture does not have one use case with the result Deviation") :-
    not 1 #count { Item : secdeva_test_archivedUseCase(_, Item),
                          field(Item, "base/fieldTypes/checklistResult", "deviation") } 1.

secdeva_test_failure("CHK8", "the use case of an archived document is a checklist item") :-
    secdeva_test_archivedUseCase(_, Item),
    base_checklistItem(Item, _).

secdeva_test_failure("CHK8", "the use case is not hidden in the tree") :-
    secdeva_test_archivedUseCase(_, Item),
    not hiddenInTreeView(Item).

secdeva_test_failure("CHK8", "unexpected failures on the use case of an archived document") :-
    secdeva_test_archivedUseCase(_, Item),
    base_policyCheckFailure(Item, _, _, _).

secdeva_test_failure("CHK8", "unexpected cryptography failures on an archived document") :-
    secdeva_test_archivedUseCase(Document, _),
    base_policyCheckFailure(Document, "Cryptography", _, _).

% The rule that denies "Approve" for the use cases applies only to a document
% with use cases. Base has other rules that deny "Approve".
secdeva_test_failure("CHK8", "an archived document is a document with use cases") :-
    secdeva_test_archivedUseCase(Document, _),
    secdeva_cryptographyDocument(Document).

% The use cases of an approved or archived document are locked, like the
% document: the content, the title, the ten fields, the transitions "Archive"
% and "Restore", and the removal of the card. The use cases of a draft are not
% locked.

secdeva_test_expectLock("CHK4 Cryptography document with an open use case", "no").
secdeva_test_expectLock("CHK7 Approved cryptography document with an open use case", "yes").
secdeva_test_expectLock("CHK8 Archived cryptography document with a deviation without a comment and details", "yes").

secdeva_test_lockUseCase(Title, Item) :-
    secdeva_test_expectLock(Title, _),
    secdeva_test_card(Title, Document),
    parent(Item, Document),
    base_projectCardType(Item, "secdeva/cardTypes/cryptographyUseCase").

secdeva_test_failure(Title, "the fixture has no use case for the lock tests") :-
    secdeva_test_expectLock(Title, _),
    not secdeva_test_lockUseCase(Title, _).

secdeva_test_failure(Title, "the document of the lock test is not locked by base") :-
    secdeva_test_expectLock(Title, "yes"),
    secdeva_test_card(Title, Document),
    not base_documentLocked(Document, _).

secdeva_test_failure(Title, "the content of the use case is not locked") :-
    secdeva_test_expectLock(Title, "yes"),
    secdeva_test_lockUseCase(Title, Item),
    not editingContentDenied(Item, _).

secdeva_test_failure(Title, "expected 11 locked fields on the use case") :-
    secdeva_test_expectLock(Title, "yes"),
    secdeva_test_lockUseCase(Title, Item),
    not 11 #count { Field : editingFieldDenied(Item, Field, _) } 11.

secdeva_test_failure(Title, "the title of the use case is not locked") :-
    secdeva_test_expectLock(Title, "yes"),
    secdeva_test_lockUseCase(Title, Item),
    not editingFieldDenied(Item, "title", _).

secdeva_test_failure(Title, "the algorithms of the use case are not locked") :-
    secdeva_test_expectLock(Title, "yes"),
    secdeva_test_lockUseCase(Title, Item),
    not editingFieldDenied(Item, "secdeva/fieldTypes/cryptographyAlgorithms", _).

secdeva_test_failure(Title, "the result of the use case is not locked") :-
    secdeva_test_expectLock(Title, "yes"),
    secdeva_test_lockUseCase(Title, Item),
    not editingFieldDenied(Item, "base/fieldTypes/checklistResult", _).

secdeva_test_failure(Title, "Archive of the use case is not denied") :-
    secdeva_test_expectLock(Title, "yes"),
    secdeva_test_lockUseCase(Title, Item),
    not transitionDenied(Item, "Archive", _).

secdeva_test_failure(Title, "Restore of the use case is not denied") :-
    secdeva_test_expectLock(Title, "yes"),
    secdeva_test_lockUseCase(Title, Item),
    not transitionDenied(Item, "Restore", _).

secdeva_test_failure(Title, "the removal of the use case is not denied") :-
    secdeva_test_expectLock(Title, "yes"),
    secdeva_test_lockUseCase(Title, Item),
    not deletingCardDenied(Item, _).

secdeva_test_useCaseLockRule(Item) :- editingContentDenied(Item, _).
secdeva_test_useCaseLockRule(Item) :- editingFieldDenied(Item, _, _).
secdeva_test_useCaseLockRule(Item) :- transitionDenied(Item, _, _).
secdeva_test_useCaseLockRule(Item) :- deletingCardDenied(Item, _).

secdeva_test_failure(Title, "the use case of a draft is locked") :-
    secdeva_test_expectLock(Title, "no"),
    secdeva_test_lockUseCase(Title, Item),
    secdeva_test_useCaseLockRule(Item).

secdeva_test_failure("CHK7", "the lock message does not name the approved document") :-
    secdeva_test_lockUseCase("CHK7 Approved cryptography document with an open use case", Item),
    not editingContentDenied(Item, "You cannot edit the use cases of an approved document. Reopen the document first.").

secdeva_test_failure("CHK8", "the lock message does not name the archived document") :-
    secdeva_test_lockUseCase("CHK8 Archived cryptography document with a deviation without a comment and details", Item),
    not editingContentDenied(Item, "You cannot edit the use cases of an archived document. Reopen the document first.").

% A use case that changed after the last review of a draft. The review tasks
% of CHK9, CHK10, and CHK11 are closed at 20:00. The use case of CHK9 was
% changed at 21:00, the use case of CHK10 was not changed after its creation,
% and the use case of CHK11 was archived at 21:00. The document cards were not
% changed after the review, so the notification of base does not show.

secdeva_test_expectChanged("CHK9 Cryptography document with a use case changed after the review", "yes").
secdeva_test_expectChanged("CHK10 Cryptography document with a use case not changed after the review", "no").
secdeva_test_expectChanged("CHK11 Cryptography document with a use case archived after the review", "yes").

secdeva_test_useCasesChangedNotification(Document) :-
    notification(Document, "Cryptography", "Use cases changed after the review", _).

secdeva_test_failure(Title, "fixture not found") :-
    secdeva_test_expectChanged(Title, _),
    not secdeva_test_card(Title, _).

secdeva_test_failure(Title, "the fixture has no current review") :-
    secdeva_test_expectChanged(Title, _),
    secdeva_test_card(Title, Document),
    not base_documentCurrentReview(Document, _).

secdeva_test_failure(Title, "the fixture does not have one use case") :-
    secdeva_test_expectChanged(Title, _),
    secdeva_test_card(Title, Document),
    not 1 #count { Item : parent(Item, Document),
                          base_projectCardType(Item, "secdeva/cardTypes/cryptographyUseCase") } 1.

secdeva_test_failure(Title, "the document card changed after the review") :-
    secdeva_test_expectChanged(Title, _),
    secdeva_test_card(Title, Document),
    notification(Document, "Document control", "Changed after the review", _).

secdeva_test_failure(Title, "the notification about changed use cases is missing") :-
    secdeva_test_expectChanged(Title, "yes"),
    secdeva_test_card(Title, Document),
    not secdeva_test_useCasesChangedNotification(Document).

secdeva_test_failure(Title, "unexpected notification about changed use cases") :-
    secdeva_test_expectChanged(Title, "no"),
    secdeva_test_card(Title, Document),
    secdeva_test_useCasesChangedNotification(Document).

% A document without a closed review, and an approved or archived document, do
% not show the notification.
secdeva_test_failure(Title, "notification about changed use cases without a current review of a draft") :-
    secdeva_test_expectDocument(Title, _, _, _),
    secdeva_test_card(Title, Document),
    secdeva_test_useCasesChangedNotification(Document).

secdeva_test_failure("CHK8", "notification about changed use cases on an archived document") :-
    secdeva_test_card("CHK8 Archived cryptography document with a deviation without a comment and details", Document),
    secdeva_test_useCasesChangedNotification(Document).

% Results

result((Subject, Reason)) :- secdeva_test_failure(Subject, Reason).

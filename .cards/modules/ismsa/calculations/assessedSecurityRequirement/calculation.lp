%
% Rules for calculating the Stage, the Assessment, and the Assessment explanation
% of an assessed security requirement.
%
% An assessed security requirement is a technical requirement for a product,
% solution, or service. It is in scope by default, as an assessed compliance
% requirement is. Its status is calculated from its reviews, its implementation
% work, and its verifications, not set by moving it in a workflow.
%
% The stage is the position of the requirement in its life cycle. It is decided in
% this order:
%    1. Out of scope: not applicable.
%    2. Failed policy checks: not OK.
%    3. A review asks for changes: not OK.
%    4. No review role has answered: not started.
%    5. Some review roles have answered, but not all: review in progress.
%    6. A verification is failing: not OK.
%    7. Implementation work is open: implementation in progress.
%    8. Verified: OK.
%    9. A verification is not ready: verification in progress.
%   10. The implementation work is done: to be verified.
%   11. Nothing implements or verifies the requirement, or everything that
%       verifies it is not applicable: content ready.
%
% The review of a requirement is optional, and it is not in use by default. See
% "The requirement review is optional" below. Without the reviews, steps 3 to 5 do not
% apply, and step 11 gives "not started" and not "content ready": a new
% requirement that nobody has worked on is not in progress.
%
% Open implementation work comes before the verifications. A requirement is not OK
% while work that implements it is still open, even when its tests pass.
%
% The stage is the only status that a person overrides. The assessment follows
% from it through ismsa_stageAssessment, so an overridden stage moves the
% assessment, the status indicator, and everything that reads the assessment.
% "Not started" and "In progress" are the assessment values of internal controls
% and compliance requirements. "Not OK" is for failures only.
%
% ismsa_securityRequirementStage(Requirement, Stage, Explanation) pairs a stage
% with its explanation. Each requirement gets exactly one stage.
%
% Extension points for other modules
%
% The extension points are in two layers. The names tell the layers apart:
%
%   - ismsa_securityRequirement...: keyed by the card key of the requirement.
%     A module that has cards adds rules for these predicates.
%   - ismsa_external...: keyed by a scope and the identifier of the requirement.
%     A connector emits these facts. It does not know the card keys.
%
% These rules turn ismsa_externalWork into ismsa_securityRequirementWork. They
% keep ismsa_externalTestResult apart from the verifications, because only the
% latest test results count.
%
% Keyed by the requirement card:
%
%   ismsa_securityRequirementVerification(Requirement, Card)
%     Card verifies Requirement, for example a detailed requirement that refines it
%     or a test review. The assessment and the workflow state of Card count in the
%     same way as for the implementations of an assessed compliance requirement.
%     This module adds the documents and reviews linked with "evidences".
%
%   ismsa_securityRequirementWork(Requirement, Item)
%     Item is work that implements Requirement, for example a task or an issue in
%     an issue tracker. This module adds the cards linked with "implements", and
%     the work from ismsa_externalWork. Only the state of the work counts: open
%     or done. ismsa_securityRequirementWorkDone(Requirement, Item) says that the
%     work is finished, and Item is open until then. A card is done when its
%     assessment is "ok" or, without an assessment, when its workflow state is
%     closed and not "Closed as not applicable". A module that adds an Item that
%     is not a card must also add
%     ismsa_securityRequirementWorkDone for it.
%
% Keyed by the scope and the identifier of the requirement:
%
%   ismsa_externalWork(Scope, Identifier, Item, State)
%     Implementation work from a connector. See "Scope" below. State is "open" or
%     "done". Item is the key of the external item, for example
%     ("cyberismo-jira", "ISSUE-123"), so that a report can show its title and its
%     link. A connector that cannot tell whether the work is finished emits
%     nothing: a commit alone does not say that a requirement is implemented.
%
%   ismsa_externalTestResult(Scope, Identifier, Run, Result, Date, Version)
%     A test result, for example from a connector that reads the test runs of CI.
%     See "Scope" below. Result is "passed" or "failed". Only the results of the
%     latest Date of a requirement count.
%
%     These rules compare Date as a string. They do not parse it. Date therefore
%     has a strict format, and all the facts for one requirement must use the
%     same one:
%
%       - a date, "YYYY-MM-DD", for example "2026-11-20", or
%       - a time in UTC to the second, "YYYY-MM-DDThh:mm:ssZ", for example
%         "2026-11-20T11:00:00Z".
%
%     A local offset such as "+02:00" and fractional seconds such as ".500" are
%     not allowed, and neither is a mixture of the two formats. Such values sort
%     in the wrong order, and an older passing result then hides a newer failing
%     one. Convert the timestamps in the connector.
%
% Scope
%
%   An identifier does not name one card. Each product, solution, or service can
%   have its own copy of the same requirement, with the same identifier. Scope is
%   the card key of the requirement, or of a card above it in the card tree, for
%   example the project of one product. It is a constant such as ismsa_abc123, as
%   in all other facts, and not a string. A fact applies to the requirements that
%   have the identifier and that are the scope card or are below it. Work and
%   test results of one product then do not count for the same requirement of
%   another product.
%
% A field
%
%   A card type of another module can have the field "Requirement review"
%   (ismsa/fieldTypes/requirementReview), for example a register of
%   requirements. The field switches the reviews on for the requirements below
%   the card. See "The requirement review is optional" below. Set the field, and
%   do not add rules for ismsa_securityRequirementReviewsOn.
%

ismsa_securityRequirement(Requirement) :-
  base_projectCardType(Requirement, "ismsa/cardTypes/assessedSecurityRequirement").

ismsa_securityRequirementInScope(Requirement) :-
  ismsa_securityRequirement(Requirement),
  field(Requirement, "workflowState", "In scope").

ismsa_securityRequirementOutOfScope(Requirement) :-
  ismsa_securityRequirement(Requirement),
  field(Requirement, "workflowState", "Out of scope").

%
% The scope of connector facts: the requirement itself and the cards above it
%

ismsa_securityRequirementUnder(Requirement, Requirement) :-
  ismsa_securityRequirement(Requirement).

ismsa_securityRequirementUnder(Requirement, Scope) :-
  ismsa_securityRequirement(Requirement),
  ancestor(Requirement, Scope).

%
% The requirement review is optional
%
% The four reviews come from IEC 62443-4-1, and not every team needs them. The
% field "Requirement review" (ismsa/fieldTypes/requirementReview) says whether
% the requirements are reviewed. Its values are "notInUse" and "fourRoles". It is
% an enum and not a boolean, so that another kind of review, for example by the
% product owner only, can be added later as a new value.
%
% A card type of another module can have the field, for example a register of
% requirements. That is where a team sets it. On a requirement the field is
% calculated: it shows the value of the nearest card above the requirement that
% has one, and "notInUse" if no card has a value. An override on the requirement
% changes the value for that requirement and for the requirements below it.
%
% When the review is not in use, the review results do not count for the stage,
% the review table does not show, and the policy checks of the review record do
% not run. The review fields keep their values.

% ismsa_securityRequirementReviewSetting(Requirement, Card, Value): Card is above
% Requirement and sets Value. For a requirement above, only an override counts,
% because its calculated value comes itself from a card above it.

ismsa_securityRequirementReviewSetting(Requirement, Card, Value) :-
  ismsa_securityRequirement(Requirement),
  ancestor(Requirement, Card),
  not ismsa_securityRequirement(Card),
  field(Card, "ismsa/fieldTypes/requirementReview", Value).

ismsa_securityRequirementReviewSetting(Requirement, Card, Value) :-
  ismsa_securityRequirement(Requirement),
  ancestor(Requirement, Card),
  ismsa_securityRequirement(Card),
  fieldOverride(Card, "ismsa/fieldTypes/requirementReview", Value).

% A value that a nearer card overrides

ismsa_securityRequirementReviewSettingOverridden(Requirement, Card) :-
  ismsa_securityRequirementReviewSetting(Requirement, Card, _),
  ismsa_securityRequirementReviewSetting(Requirement, Nearer, _),
  ancestor(Nearer, Card).

fieldCalculated(Requirement, "ismsa/fieldTypes/requirementReview", Value) :-
  ismsa_securityRequirementReviewSetting(Requirement, Card, Value),
  not ismsa_securityRequirementReviewSettingOverridden(Requirement, Card).

fieldCalculated(Requirement, "ismsa/fieldTypes/requirementReview", "notInUse") :-
  ismsa_securityRequirement(Requirement),
  not ismsa_securityRequirementReviewSetting(Requirement, _, _).

% The body reads the field and not the calculated value, so that an override on
% the requirement decides.

ismsa_securityRequirementReviewsOn(Requirement) :-
  ismsa_securityRequirement(Requirement),
  field(Requirement, "ismsa/fieldTypes/requirementReview", "fourRoles").

%
% Reviews: one result field for each review role
%

% ismsa_securityRequirementReview(Order, Role, ResultField, ReviewerField, DateField, CommentField)
% These fields are not in the metadata of the card. The report
% ismsa/reports/securityRequirementReviews shows them as a table in the content.

ismsa_securityRequirementReview(1, "Architecture",
  "ismsa/fieldTypes/architectureReview", "ismsa/fieldTypes/architectureReviewer",
  "ismsa/fieldTypes/architectureReviewDate", "ismsa/fieldTypes/architectureReviewComment").
ismsa_securityRequirementReview(2, "Testing",
  "ismsa/fieldTypes/testReview", "ismsa/fieldTypes/testReviewer",
  "ismsa/fieldTypes/testReviewDate", "ismsa/fieldTypes/testReviewComment").
ismsa_securityRequirementReview(3, "Security",
  "ismsa/fieldTypes/securityReview", "ismsa/fieldTypes/securityReviewer",
  "ismsa/fieldTypes/securityReviewDate", "ismsa/fieldTypes/securityReviewComment").
ismsa_securityRequirementReview(4, "Product owner",
  "ismsa/fieldTypes/productOwnerReview", "ismsa/fieldTypes/productOwnerReviewer",
  "ismsa/fieldTypes/productOwnerReviewDate", "ismsa/fieldTypes/productOwnerReviewComment").

ismsa_securityRequirementReviewField(Field) :-
  ismsa_securityRequirementReview(_, _, Field, _, _, _).

ismsa_securityRequirementReviewDone(Requirement, Field) :-
  ismsa_securityRequirement(Requirement),
  ismsa_securityRequirementReviewField(Field),
  field(Requirement, Field, Result),
  Result != "open".

ismsa_securityRequirementReviewOpen(Requirement) :-
  ismsa_securityRequirementReviewsOn(Requirement),
  ismsa_securityRequirementReviewField(Field),
  not ismsa_securityRequirementReviewDone(Requirement, Field).

% A review role of a requirement in scope that has not answered yet. The report
% ismsa/reports/securityRequirementReviews shows the button "Approve" for these
% roles only, and the program of the button records nothing for any other role.
% A result that a role has given is changed by hand or with "Reopen reviews".

ismsa_securityRequirementReviewWaiting(Requirement, Field) :-
  ismsa_securityRequirementInScope(Requirement),
  ismsa_securityRequirementReviewsOn(Requirement),
  ismsa_securityRequirementReviewField(Field),
  not ismsa_securityRequirementReviewDone(Requirement, Field).

% A requirement that at least one review role has answered is under review, even
% when the other roles have not answered yet.

ismsa_securityRequirementReviewStarted(Requirement) :-
  ismsa_securityRequirementReviewsOn(Requirement),
  ismsa_securityRequirementReviewDone(Requirement, _).

ismsa_securityRequirementReviewChangesNeeded(Requirement) :-
  ismsa_securityRequirementReviewsOn(Requirement),
  ismsa_securityRequirementReviewField(Field),
  field(Requirement, Field, "deviation").

%
% Implementation work: the cards and the external items that implement the
% requirement
%
% A security requirement that is linked to another one with "implements" is not
% implementation work, and these rules ignore the link. A detailed requirement
% verifies a general one instead. The module that has the detailed requirements
% says so with ismsa_securityRequirementVerification, see above.
%
% A card without an assessment counts by its workflow state. The task workflows
% of base have two closed states, "Closed as done" and "Closed as not
% applicable". A card in the second one is not applicable: it is excluded, and it
% is not done work or a complete verification.

ismsa_securityRequirementClosedNotApplicable(Card) :-
  field(Card, "workflowState", "Closed as not applicable"),
  not field(Card, "base/fieldTypes/assessment", _).

ismsa_securityRequirementWork(Requirement, Card) :-
  ismsa_securityRequirement(Requirement),
  link(Card, Requirement, "ismsa/linkTypes/implements"),
  not ismsa_securityRequirement(Card).

ismsa_securityRequirementWorkDone(Requirement, Card) :-
  ismsa_securityRequirementWork(Requirement, Card),
  field(Card, "base/fieldTypes/assessment", "ok").

ismsa_securityRequirementWorkDone(Requirement, Card) :-
  ismsa_securityRequirementWork(Requirement, Card),
  not field(Card, "base/fieldTypes/assessment", _),
  field(Card, "workflowStateCategory", "closed"),
  not ismsa_securityRequirementClosedNotApplicable(Card).

ismsa_securityRequirementWorkExcluded(Requirement, Card) :-
  ismsa_securityRequirementWork(Requirement, Card),
  field(Card, "base/fieldTypes/assessment", "notApplicable").

ismsa_securityRequirementWorkExcluded(Requirement, Card) :-
  ismsa_securityRequirementWork(Requirement, Card),
  ismsa_securityRequirementClosedNotApplicable(Card).

ismsa_securityRequirementWork(Requirement, Item) :-
  ismsa_securityRequirementUnder(Requirement, Scope),
  field(Requirement, "base/fieldTypes/identifier", Identifier),
  ismsa_externalWork(Scope, Identifier, Item, _).

ismsa_securityRequirementWorkDone(Requirement, Item) :-
  ismsa_securityRequirementUnder(Requirement, Scope),
  field(Requirement, "base/fieldTypes/identifier", Identifier),
  ismsa_externalWork(Scope, Identifier, Item, "done").

ismsa_securityRequirementWorkOpen(Requirement, Item) :-
  ismsa_securityRequirementWork(Requirement, Item),
  not ismsa_securityRequirementWorkDone(Requirement, Item),
  not ismsa_securityRequirementWorkExcluded(Requirement, Item).

%
% Verifications: cards that verify the requirement
%

ismsa_securityRequirementVerification(Requirement, Card) :-
  ismsa_securityRequirement(Requirement),
  link(Card, Requirement, "ismsa/linkTypes/evidences").

ismsa_securityRequirementVerificationComplete(Requirement, Card) :-
  ismsa_securityRequirementVerification(Requirement, Card),
  field(Card, "base/fieldTypes/assessment", "ok").

ismsa_securityRequirementVerificationComplete(Requirement, Card) :-
  ismsa_securityRequirementVerification(Requirement, Card),
  not field(Card, "base/fieldTypes/assessment", _),
  field(Card, "workflowStateCategory", "closed"),
  not ismsa_securityRequirementClosedNotApplicable(Card).

ismsa_securityRequirementVerificationExcluded(Requirement, Card) :-
  ismsa_securityRequirementVerification(Requirement, Card),
  field(Card, "base/fieldTypes/assessment", "notApplicable").

ismsa_securityRequirementVerificationExcluded(Requirement, Card) :-
  ismsa_securityRequirementVerification(Requirement, Card),
  ismsa_securityRequirementClosedNotApplicable(Card).

ismsa_securityRequirementVerificationFailing(Requirement, Card) :-
  ismsa_securityRequirementVerification(Requirement, Card),
  field(Card, "base/fieldTypes/assessment", "notOk").

ismsa_securityRequirementVerificationFailing(Requirement, Card) :-
  ismsa_securityRequirementVerification(Requirement, Card),
  base_policyCheckFailure(Card, _, _, _).

ismsa_securityRequirementVerificationPending(Requirement, Card) :-
  ismsa_securityRequirementVerification(Requirement, Card),
  not ismsa_securityRequirementVerificationComplete(Requirement, Card),
  not ismsa_securityRequirementVerificationExcluded(Requirement, Card),
  not ismsa_securityRequirementVerificationFailing(Requirement, Card).

%
% Test results keyed by the scope and the identifier of the requirement
%

ismsa_securityRequirementTest(Requirement, Result, Date) :-
  ismsa_securityRequirementUnder(Requirement, Scope),
  field(Requirement, "base/fieldTypes/identifier", Identifier),
  ismsa_externalTestResult(Scope, Identifier, _, Result, Date, _).

ismsa_securityRequirementTestLater(Requirement, Date) :-
  ismsa_securityRequirementTest(Requirement, _, Date),
  ismsa_securityRequirementTest(Requirement, _, LaterDate),
  LaterDate > Date.

ismsa_securityRequirementLatestTest(Requirement, Result) :-
  ismsa_securityRequirementTest(Requirement, Result, Date),
  not ismsa_securityRequirementTestLater(Requirement, Date).

ismsa_securityRequirementTestFailing(Requirement) :-
  ismsa_securityRequirementLatestTest(Requirement, "failed").

ismsa_securityRequirementTestPassing(Requirement) :-
  ismsa_securityRequirementLatestTest(Requirement, "passed"),
  not ismsa_securityRequirementTestFailing(Requirement).

%
% Summary predicates
%

ismsa_securityRequirementFailing(Requirement) :-
  ismsa_securityRequirementVerificationFailing(Requirement, _).

ismsa_securityRequirementFailing(Requirement) :-
  ismsa_securityRequirementTestFailing(Requirement).

ismsa_securityRequirementVerified(Requirement) :-
  ismsa_securityRequirementVerificationComplete(Requirement, _).

ismsa_securityRequirementVerified(Requirement) :-
  ismsa_securityRequirementTestPassing(Requirement).

ismsa_securityRequirementHasVerification(Requirement) :-
  ismsa_securityRequirementVerification(Requirement, _).

ismsa_securityRequirementHasVerification(Requirement) :-
  ismsa_securityRequirementLatestTest(Requirement, _).

ismsa_securityRequirementHasWork(Requirement) :-
  ismsa_securityRequirementWork(Requirement, Item),
  not ismsa_securityRequirementWorkExcluded(Requirement, Item).

ismsa_securityRequirementWorkPending(Requirement) :-
  ismsa_securityRequirementWorkOpen(Requirement, _).

% The requirement is in scope, has no policy check failures, and its reviews are
% done without requests for changes, or the reviews are not in use. Only then do
% the implementation work and the verifications decide.

ismsa_securityRequirementReviewed(Requirement) :-
  ismsa_securityRequirementInScope(Requirement),
  not base_policyCheckFailure(Requirement, _, _, _),
  not ismsa_securityRequirementReviewChangesNeeded(Requirement),
  not ismsa_securityRequirementReviewOpen(Requirement).

%
% The stage
%
% ismsa_securityRequirementStageCase(Requirement, Case) says which step of the
% order above decides. The bodies of the rules are mutually exclusive, so that
% each requirement gets exactly one case. The stage and the explanation of a
% case depend on whether the reviews are in use, see the table below.

ismsa_securityRequirementStageCase(Requirement, "outOfScope") :-
  ismsa_securityRequirementOutOfScope(Requirement).

ismsa_securityRequirementStageCase(Requirement, "policyFailure") :-
  ismsa_securityRequirementInScope(Requirement),
  base_policyCheckFailure(Requirement, _, _, _).

ismsa_securityRequirementStageCase(Requirement, "changesNeeded") :-
  ismsa_securityRequirementInScope(Requirement),
  not base_policyCheckFailure(Requirement, _, _, _),
  ismsa_securityRequirementReviewChangesNeeded(Requirement).

ismsa_securityRequirementStageCase(Requirement, "notReviewed") :-
  ismsa_securityRequirementInScope(Requirement),
  not base_policyCheckFailure(Requirement, _, _, _),
  not ismsa_securityRequirementReviewChangesNeeded(Requirement),
  ismsa_securityRequirementReviewOpen(Requirement),
  not ismsa_securityRequirementReviewStarted(Requirement).

ismsa_securityRequirementStageCase(Requirement, "partlyReviewed") :-
  ismsa_securityRequirementInScope(Requirement),
  not base_policyCheckFailure(Requirement, _, _, _),
  not ismsa_securityRequirementReviewChangesNeeded(Requirement),
  ismsa_securityRequirementReviewOpen(Requirement),
  ismsa_securityRequirementReviewStarted(Requirement).

ismsa_securityRequirementStageCase(Requirement, "verificationFailing") :-
  ismsa_securityRequirementReviewed(Requirement),
  ismsa_securityRequirementFailing(Requirement).

ismsa_securityRequirementStageCase(Requirement, "implementationOpen") :-
  ismsa_securityRequirementReviewed(Requirement),
  not ismsa_securityRequirementFailing(Requirement),
  ismsa_securityRequirementWorkPending(Requirement).

ismsa_securityRequirementStageCase(Requirement, "verified") :-
  ismsa_securityRequirementReviewed(Requirement),
  not ismsa_securityRequirementFailing(Requirement),
  not ismsa_securityRequirementWorkPending(Requirement),
  not ismsa_securityRequirementVerificationPending(Requirement, _),
  ismsa_securityRequirementVerified(Requirement).

ismsa_securityRequirementStageCase(Requirement, "verificationPending") :-
  ismsa_securityRequirementReviewed(Requirement),
  not ismsa_securityRequirementFailing(Requirement),
  not ismsa_securityRequirementWorkPending(Requirement),
  ismsa_securityRequirementVerificationPending(Requirement, _).

ismsa_securityRequirementStageCase(Requirement, "implementationDone") :-
  ismsa_securityRequirementReviewed(Requirement),
  not ismsa_securityRequirementFailing(Requirement),
  not ismsa_securityRequirementVerificationPending(Requirement, _),
  not ismsa_securityRequirementVerified(Requirement),
  ismsa_securityRequirementHasWork(Requirement),
  not ismsa_securityRequirementWorkPending(Requirement).

ismsa_securityRequirementStageCase(Requirement, "verificationNotApplicable") :-
  ismsa_securityRequirementReviewed(Requirement),
  not ismsa_securityRequirementFailing(Requirement),
  not ismsa_securityRequirementVerificationPending(Requirement, _),
  not ismsa_securityRequirementVerified(Requirement),
  not ismsa_securityRequirementHasWork(Requirement),
  ismsa_securityRequirementHasVerification(Requirement).

ismsa_securityRequirementStageCase(Requirement, "nothingYet") :-
  ismsa_securityRequirementReviewed(Requirement),
  not ismsa_securityRequirementFailing(Requirement),
  not ismsa_securityRequirementVerificationPending(Requirement, _),
  not ismsa_securityRequirementVerified(Requirement),
  not ismsa_securityRequirementHasWork(Requirement),
  not ismsa_securityRequirementHasVerification(Requirement).

% ismsa_securityRequirementStageText(Case, Reviews, Stage, Explanation)
% Reviews is "on" or "off". The cases "changesNeeded", "notReviewed", and
% "partlyReviewed" do not occur when the reviews are not in use. Without the
% reviews, a requirement that nothing implements or verifies is not started,
% and the stage "content ready" does not occur.

ismsa_securityRequirementStageText("outOfScope", ("on"; "off"), "notApplicable", "The requirement has been marked out of scope").
ismsa_securityRequirementStageText("policyFailure", ("on"; "off"), "notOk", "The requirement has failed policy checks").
ismsa_securityRequirementStageText("changesNeeded", "on", "notOk", "A review of the requirement asks for changes").
ismsa_securityRequirementStageText("notReviewed", "on", "notStarted", "The requirement is in scope, but no review role has answered yet").
ismsa_securityRequirementStageText("partlyReviewed", "on", "reviewInProgress", "The requirement is under review, but the review roles have not all answered yet").

ismsa_securityRequirementStageText("verificationFailing", "on", "notOk", "The requirement has been reviewed, but a verification is failing").
ismsa_securityRequirementStageText("verificationFailing", "off", "notOk", "A verification of the requirement is failing").

ismsa_securityRequirementStageText("implementationOpen", "on", "implementationInProgress", "The requirement has been reviewed, and the implementation work is under way").
ismsa_securityRequirementStageText("implementationOpen", "off", "implementationInProgress", "The implementation work is under way").

ismsa_securityRequirementStageText("verified", "on", "ok", "The requirement has been reviewed and verified").
ismsa_securityRequirementStageText("verified", "off", "ok", "The requirement has been verified").

ismsa_securityRequirementStageText("verificationPending", "on", "verificationInProgress", "The requirement has been reviewed, but a verification is not ready yet").
ismsa_securityRequirementStageText("verificationPending", "off", "verificationInProgress", "A verification of the requirement is not ready yet").

ismsa_securityRequirementStageText("implementationDone", ("on"; "off"), "toBeVerified", "The implementation work is done, but nothing verifies the requirement yet").

ismsa_securityRequirementStageText("verificationNotApplicable", "on", "contentReady", "The requirement has been reviewed, but everything that verifies it is not applicable").
ismsa_securityRequirementStageText("verificationNotApplicable", "off", "notStarted", "The requirement is in scope, but everything that verifies it is not applicable").

ismsa_securityRequirementStageText("nothingYet", "on", "contentReady", "The requirement has been reviewed, but nothing implements or verifies it yet").
ismsa_securityRequirementStageText("nothingYet", "off", "notStarted", "The requirement is in scope, but nothing implements or verifies it yet").

ismsa_securityRequirementReviewMode(Requirement, "on") :-
  ismsa_securityRequirement(Requirement),
  ismsa_securityRequirementReviewsOn(Requirement).

ismsa_securityRequirementReviewMode(Requirement, "off") :-
  ismsa_securityRequirement(Requirement),
  not ismsa_securityRequirementReviewsOn(Requirement).

ismsa_securityRequirementStage(Requirement, Stage, Explanation) :-
  ismsa_securityRequirementStageCase(Requirement, Case),
  ismsa_securityRequirementReviewMode(Requirement, Reviews),
  ismsa_securityRequirementStageText(Case, Reviews, Stage, Explanation).

%
% The assessment follows from the stage
%

ismsa_stageAssessment("notStarted", "notStarted").
ismsa_stageAssessment("reviewInProgress", "inProgress").
ismsa_stageAssessment("contentReady", "inProgress").
ismsa_stageAssessment("implementationInProgress", "inProgress").
ismsa_stageAssessment("toBeVerified", "inProgress").
ismsa_stageAssessment("verificationInProgress", "inProgress").
ismsa_stageAssessment("ok", "ok").
ismsa_stageAssessment("notOk", "notOk").
ismsa_stageAssessment("notApplicable", "notApplicable").

%
% The calculated fields
%

fieldCalculated(Requirement, "ismsa/fieldTypes/securityRequirementStage", Stage) :-
  ismsa_securityRequirementStage(Requirement, Stage, _).

% The body reads the field and not the calculated value, so that an overridden
% stage moves the assessment with it.

fieldCalculated(Requirement, "base/fieldTypes/assessment", Assessment) :-
  ismsa_securityRequirement(Requirement),
  field(Requirement, "ismsa/fieldTypes/securityRequirementStage", Stage),
  ismsa_stageAssessment(Stage, Assessment).

% An overridden stage has no calculated explanation. Overriding is how a team
% without a connector tracks the stage by hand, and how a requirement that was
% verified before these rules existed is attested. The policy check below asks for
% the explanation. On this card type the field is displayed as "Stage explanation",
% because it explains the stage, and the assessment follows from the stage.

fieldCalculated(Requirement, "base/fieldTypes/assessmentExplanation", Explanation) :-
  ismsa_securityRequirementStage(Requirement, _, Explanation),
  not fieldOverride(Requirement, "ismsa/fieldTypes/securityRequirementStage", _).

policyCheckSuccess(Requirement, "Security requirement assessment", @concatenate("Requirement is acceptable: ", Explanation)) :-
  ismsa_securityRequirement(Requirement),
  field(Requirement, "base/fieldTypes/assessment", "ok"),
  field(Requirement, "base/fieldTypes/assessmentExplanation", Explanation).

policyCheckSuccess(Requirement, "Security requirement assessment", @concatenate("Requirement is acceptable: ", Explanation)) :-
  ismsa_securityRequirement(Requirement),
  field(Requirement, "base/fieldTypes/assessment", "notApplicable"),
  field(Requirement, "base/fieldTypes/assessmentExplanation", Explanation).

% An overridden stage hides what the rules calculate, so the reader is told what
% the rules say. An override without an explanation fails the policy check below
% instead, and that failure is itself what the rules would calculate, so the
% notification waits until the person has explained the override.

notification(
  Requirement,
  "Security requirement",
  "The stage has been overridden",
  @concatenate("The rules calculate a different stage. ", Explanation)
) :-
  ismsa_securityRequirement(Requirement),
  fieldOverride(Requirement, "ismsa/fieldTypes/securityRequirementStage", Override),
  fieldOverride(Requirement, "base/fieldTypes/assessmentExplanation", _),
  ismsa_securityRequirementStage(Requirement, Calculated, Explanation),
  Calculated != Override.

%
% The record of a review: who reviewed, when, and a comment
%
% A review that has a result needs a reviewer and a date. "Changes needed" and
% "Not applicable" also need a comment, as the checklist of base does. These
% checks run only when the reviews are in use.

ismsa_securityRequirementReviewAnswered(Requirement, Order, Result) :-
  ismsa_securityRequirementInScope(Requirement),
  ismsa_securityRequirementReviewsOn(Requirement),
  ismsa_securityRequirementReview(Order, _, ResultField, _, _, _),
  field(Requirement, ResultField, Result),
  Result != "open".

policyCheckFailure(
  Requirement,
  "Security requirement",
  "Reviewer missing",
  @concatenate("The review has a result, but no reviewer. Role: ", Role),
  ReviewerField
) :-
  ismsa_securityRequirementReviewAnswered(Requirement, Order, _),
  ismsa_securityRequirementReview(Order, Role, _, ReviewerField, _, _),
  not field(Requirement, ReviewerField, _).

policyCheckFailure(
  Requirement,
  "Security requirement",
  "Review date missing",
  @concatenate("The review has a result, but no date. Role: ", Role),
  DateField
) :-
  ismsa_securityRequirementReviewAnswered(Requirement, Order, _),
  ismsa_securityRequirementReview(Order, Role, _, _, DateField, _),
  not field(Requirement, DateField, _).

policyCheckFailure(
  Requirement,
  "Security requirement",
  "Review comment missing",
  @concatenate("A review that asks for changes or is not applicable needs a comment. Role: ", Role),
  CommentField
) :-
  ismsa_securityRequirementReviewAnswered(Requirement, Order, Result),
  Result = ("deviation"; "notApplicable"),
  ismsa_securityRequirementReview(Order, Role, _, _, _, CommentField),
  not field(Requirement, CommentField, _).

% "Reopen reviews" starts a new review round, for example after the text of the
% requirement has changed. It sets each result back to "Not reviewed", and it
% clears the reviewers and the dates. A result of the new round then never stands
% next to the reviewer or the date of the earlier round, and the policy checks
% above ask for the reviewer again. The comments stay, so that the reviewers of
% the new round see what the earlier round asked for.

onTransitionSetField(Requirement, "Reopen reviews", Requirement, ResultField, "open") :-
  ismsa_securityRequirement(Requirement),
  ismsa_securityRequirementReviewField(ResultField).

onTransitionSetField(Requirement, "Reopen reviews", Requirement, ReviewerField, null) :-
  ismsa_securityRequirement(Requirement),
  ismsa_securityRequirementReview(_, _, _, ReviewerField, _, _).

onTransitionSetField(Requirement, "Reopen reviews", Requirement, DateField, null) :-
  ismsa_securityRequirement(Requirement),
  ismsa_securityRequirementReview(_, _, _, _, DateField, _).

% A new review round has no meaning when the reviews are not in use.

transitionDenied(
  Requirement,
  "Reopen reviews",
  "The requirement review is not in use for this requirement. To use it, set the field \"Requirement review\" on a card above the requirement, or override it on the requirement."
) :-
  ismsa_securityRequirement(Requirement),
  not ismsa_securityRequirementReviewsOn(Requirement).

%
% A justification is required to mark the requirement out of scope
%

transitionDenied(
  Requirement,
  "Mark out of scope",
  "To mark this requirement as out of scope, you must first provide a justification. Fill in the scoping justification field."
) :-
  ismsa_securityRequirement(Requirement),
  not field(Requirement, "base/fieldTypes/justification", _).

policyCheckFailure(
  Requirement,
  "Security requirement",
  "Justification missing",
  "A scoping justification is mandatory for requirements that have been marked out of scope. Set this field",
  "base/fieldTypes/justification"
) :-
  ismsa_securityRequirementOutOfScope(Requirement),
  not field(Requirement, "base/fieldTypes/justification", _).

policyCheckFailure(
  Requirement,
  "Security requirement",
  "Explanation not given for overridden stage",
  "The stage field has been overridden, but the stage explanation has not been updated. Explain the stage by overriding the stage explanation field.",
  "base/fieldTypes/assessmentExplanation"
) :-
  ismsa_securityRequirement(Requirement),
  fieldOverride(Requirement, "ismsa/fieldTypes/securityRequirementStage", _),
  not fieldOverride(Requirement, "base/fieldTypes/assessmentExplanation", _).

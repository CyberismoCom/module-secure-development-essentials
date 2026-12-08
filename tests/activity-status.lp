%* Assertion tests for the activity status (secdeva/calculations/activityStatus)

Run from the project root:

    cyberismo calc run tests/activity-status.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are the activities of "Test content" > "Test project" and
"Layered test project". The tests find them by the titles of the project and
the activity.

The tests cover:
- the activities of a development project,
- the status and the explanation of each piece of linked evidence,
- the register items that fail policy checks, for the risk register,
- the planned evidence that is missing, and the template to create it,
- the tone of each assessment value,
- the tree, which hides the evidence but not the registers, the threat
  models, the activities, or the phases.
*%

secdeva_test_activity(ProjectTitle, Title, Control) :-
    secdeva_activity(Control),
    field(Control, "title", Title),
    secdeva_closestProject(Control, Project),
    field(Project, "title", ProjectTitle).

secdeva_test_card(Title, Card) :-
    field(Card, "title", Title),
    projectCard(Card).

% Activities
%
% Each internal control of a development project is an activity.

secdeva_test_failure("Test project", "an internal control is not an activity") :-
    secdeva_closestProject(Control, Project),
    field(Project, "title", "Test project"),
    base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
    not secdeva_activity(Control).

secdeva_test_failure("Test project", "the project has no activities") :-
    not secdeva_test_activity("Test project", _, _).

% Status of the evidence
%
% Each evidence that is linked to an activity has exactly one status row, with
% the assessment and the explanation of the evidence card.

secdeva_test_failure(Title, "linked evidence has no status row") :-
    secdeva_activity(Control),
    link(Evidence, Control, "ismsa/linkTypes/evidences"),
    not secdeva_activityEvidence(Control, Evidence, _, _),
    field(Evidence, "title", Title).

secdeva_test_failure(Title, "linked evidence has more than one status row") :-
    secdeva_activityEvidence(Control, Evidence, A1, X1),
    secdeva_activityEvidence(Control, Evidence, A2, X2),
    (A1, X1) != (A2, X2),
    field(Evidence, "title", Title).

secdeva_test_failure(Title, "the status row does not match the evidence card") :-
    secdeva_activityEvidence(_, Evidence, Assessment, Explanation),
    field(Evidence, "title", Title),
    field(Evidence, "base/fieldTypes/assessmentExplanation", CardExplanation),
    field(Evidence, "base/fieldTypes/assessment", CardAssessment),
    (Assessment, Explanation) != (CardAssessment, CardExplanation).

secdeva_test_failure("DT3", "the development tools document is not open with its explanation") :-
    secdeva_test_activity("Test project", "Manage development tools", Control),
    secdeva_test_card("DT3 Development tools document with a complete tool and an archived tool", Evidence),
    not secdeva_activityEvidence(Control, Evidence, "open", "The document has not yet been submitted for approval").

% Register items that need attention
%
% The risk register is evidence of "Manage high-level risks". The risks ARL1 and
% ARL4 fail policy checks, so the activity names them with the title of the
% failed check. A risk that passes its policy checks is not named.

secdeva_test_expectedRiskFailure("ARL1 High initial risk, no controls",
    "Controls must be identified unless risk level is acceptable").
secdeva_test_expectedRiskFailure("ARL4 Accepted with residual risk above the acceptable level",
    "Risks can only be accepted if the risk level is acceptable").

secdeva_test_failure(RiskTitle, "the failing risk is not named in the activity") :-
    secdeva_test_expectedRiskFailure(RiskTitle, CheckTitle),
    secdeva_test_activity("Test project", "Manage high-level risks", Control),
    secdeva_test_card(RiskTitle, Risk),
    not secdeva_activityItemFailure(Control, _, Risk, CheckTitle, _).

secdeva_test_failure(RiskTitle, "a risk without policy check failures is named in the activity") :-
    secdeva_activityItemFailure(_, _, Risk, _, _),
    not base_policyCheckFailure(Risk, _, _, _),
    field(Risk, "title", RiskTitle).

secdeva_test_failure(Title, "a register item failure has no message") :-
    secdeva_activityItemFailure(_, _, Item, _, ""),
    field(Item, "title", Title).

% Planned evidence that is missing
%
% Each activity lists the planned evidence that the project does not have yet.
% Evidence that exists is not listed. Each missing evidence of a development
% project has a template, so the activity can show a button to create it.

secdeva_test_failure("Manage development tools", "existing evidence is listed as missing") :-
    secdeva_test_activity("Test project", "Manage development tools", Control),
    secdeva_activityMissingEvidence(Control, "secdeva_document_development-tools", _).

secdeva_test_failure("Ensure competence", "missing competence review is not listed") :-
    secdeva_test_activity("Test project", "Ensure competence", Control),
    not secdeva_activityMissingEvidence(Control, "secdeva_review_competence", "Competence review").

% The activity lists missing evidence when the control misses planned evidence,
% so that the status block and the assessment of the control agree.

secdeva_test_failure(Title, "the activity lists missing evidence, but the control misses none") :-
    secdeva_activityMissingEvidence(Control, _, _),
    link(_, Control, "ismsa/linkTypes/evidences"),
    not ismsa_internalControlMissingEvidence(Control),
    field(Control, "title", Title).

secdeva_test_failure(Title, "the control misses planned evidence, but the activity lists none") :-
    secdeva_activity(Control),
    ismsa_internalControlMissingEvidence(Control),
    field(Control, "base/fieldTypes/identifier", Identifier),
    secdeva_evidence(Identifier, _, _),
    not secdeva_activityMissingEvidence(Control, _, _),
    field(Control, "title", Title).

secdeva_test_failure(EvidenceIdentifier, "missing evidence has no template") :-
    secdeva_activityMissingEvidence(_, EvidenceIdentifier, _),
    not secdeva_evidenceTemplate(EvidenceIdentifier, _, _, _).

secdeva_test_failure(EvidenceIdentifier, "evidence has more than one template") :-
    secdeva_evidenceTemplate(EvidenceIdentifier, T1, _, _),
    secdeva_evidenceTemplate(EvidenceIdentifier, T2, _, _),
    T1 != T2.

secdeva_test_templateCreates(Template, EvidenceIdentifier) :-
    templateCard(Card),
    parent(Card, Template),
    field(Card, "base/fieldTypes/identifier", EvidenceIdentifier).

secdeva_test_failure(Template, "the template does not create the evidence") :-
    secdeva_evidenceTemplate(EvidenceIdentifier, Template, _, _),
    not secdeva_test_templateCreates(Template, EvidenceIdentifier).

secdeva_test_failure(PhaseIdentifier, "the phase of a template is not a phase of the test project") :-
    secdeva_evidenceTemplate(_, _, _, PhaseIdentifier),
    not secdeva_test_phase(PhaseIdentifier).

secdeva_test_phase(PhaseIdentifier) :-
    field(Phase, "base/fieldTypes/identifier", PhaseIdentifier),
    secdeva_closestProject(Phase, Project),
    field(Project, "title", "Test project").

% Tones
%
% Each value of the assessment field has exactly one tone.

secdeva_test_assessment("open").
secdeva_test_assessment("notStarted").
secdeva_test_assessment("inProgress").
secdeva_test_assessment("ok").
secdeva_test_assessment("notOk").
secdeva_test_assessment("notApplicable").

secdeva_test_failure(Assessment, "the assessment has no tone") :-
    secdeva_test_assessment(Assessment),
    not secdeva_assessmentTone(Assessment, _).

secdeva_test_failure(Assessment, "the assessment has more than one tone") :-
    secdeva_assessmentTone(Assessment, T1),
    secdeva_assessmentTone(Assessment, T2),
    T1 != T2.

% The tree
%
% The evidence of an activity is hidden in the tree, for example the development
% tools document DT3. Registers and threat models stay. No activity and no phase
% is hidden, so the progress of the phases does not change.

secdeva_test_failure(Title, "the evidence is shown in the tree") :-
    secdeva_test_hiddenEvidence(Title),
    secdeva_test_card(Title, Card),
    not hiddenInTreeView(Card).

secdeva_test_hiddenEvidence("DT3 Development tools document with a complete tool and an archived tool").

secdeva_test_failure(Title, "a register is hidden in the tree") :-
    secdeva_register(Register),
    secdeva_closestProject(Register, Project),
    field(Project, "title", "Test project"),
    hiddenInTreeView(Register),
    field(Register, "title", Title).

secdeva_test_failure(Title, "a threat model is hidden in the tree") :-
    base_projectCardType(ThreatModel, "secdeva/cardTypes/threatModel"),
    link(ThreatModel, _, "ismsa/linkTypes/evidences"),
    hiddenInTreeView(ThreatModel),
    field(ThreatModel, "title", Title).

secdeva_test_failure(Title, "an activity is hidden in the tree") :-
    secdeva_test_activity("Test project", Title, Control),
    hiddenInTreeView(Control).

secdeva_test_failure(Title, "a phase is hidden in the tree") :-
    field(Phase, "base/fieldTypes/identifier", Identifier),
    secdeva_copyProgressMetric(_, Identifier),
    secdeva_closestProject(Phase, Project),
    field(Project, "title", "Test project"),
    hiddenInTreeView(Phase),
    field(Phase, "title", Title).

result((Subject, Reason)) :- secdeva_test_failure(Subject, Reason).

%* Assertion tests for the activity status (secdeva/calculations/activityStatus)

Run from the project root:

    cyberismo calc run tests/activity-status.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are the activities of "Test content" > "Test project" and
"Layered test project". The tests find them by the titles of the project and
the activity.

The tests cover:
- the activities of a development project,
- the status and the explanation of each piece of counted evidence, and the
  earlier evidence that does not count,
- the register items that fail policy checks, for the risk register,
- the planned evidence that is missing, and the template to create it,
- the tone of each assessment value,
- the tree, which hides the phase registers with their activities and the
  evidence, but not the other registers, the threat models, or the phases.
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
% Each evidence that is linked to an activity is either counted, with exactly one
% status row that has the assessment and the explanation of the evidence card, or
% earlier evidence that does not count. The fixtures under "Testing - activity
% status" cover the earlier evidence: AS1 is a competence review that the later
% review AS2 replaces, and AS3 is an archived security context document.

secdeva_test_failure(Title, "linked evidence is neither a status row nor earlier evidence") :-
    secdeva_activity(Control),
    link(Evidence, Control, "ismsa/linkTypes/evidences"),
    not secdeva_activityEvidence(Control, Evidence, _, _),
    not secdeva_activityEarlierEvidence(Control, Evidence),
    field(Evidence, "title", Title).

secdeva_test_failure(Title, "earlier evidence has a status row") :-
    secdeva_activityEarlierEvidence(Control, Evidence),
    secdeva_activityEvidence(Control, Evidence, _, _),
    field(Evidence, "title", Title).

secdeva_test_expectedEvidence("Ensure competence", "AS2 Later competence review that passed", "counted").
secdeva_test_expectedEvidence("Ensure competence", "AS1 Earlier competence review that failed", "earlier").
secdeva_test_expectedEvidence("Document product security context", "AS3 Archived security context", "earlier").

secdeva_test_failure(Title, "the fixture is not counted evidence of its activity") :-
    secdeva_test_expectedEvidence(ActivityTitle, Title, "counted"),
    secdeva_test_activity("Test project", ActivityTitle, Control),
    secdeva_test_card(Title, Evidence),
    not secdeva_activityEvidence(Control, Evidence, _, _).

secdeva_test_failure(Title, "the fixture is not earlier evidence of its activity") :-
    secdeva_test_expectedEvidence(ActivityTitle, Title, "earlier"),
    secdeva_test_activity("Test project", ActivityTitle, Control),
    secdeva_test_card(Title, Evidence),
    not secdeva_activityEarlierEvidence(Control, Evidence).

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

secdeva_test_failure("Review security design", "missing security design review is not listed") :-
    secdeva_test_activity("Test project", "Review security design", Control),
    not secdeva_activityMissingEvidence(Control, "secdeva_review_security-design", _).

% A superseded review does not make its kind of review missing, because a later
% review of the same kind exists. An archived document does not fill the plan.

secdeva_test_failure("Ensure competence", "the competence review is listed as missing") :-
    secdeva_test_activity("Test project", "Ensure competence", Control),
    secdeva_activityMissingEvidence(Control, "secdeva_review_competence", _).

secdeva_test_failure("Document product security context", "the archived security context fills the plan") :-
    secdeva_test_activity("Test project", "Document product security context", Control),
    not secdeva_activityMissingEvidence(Control, "secdeva_document_security-context", _).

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

% Each planned evidence of an activity has a create button on the activity page,
% except a register, which the project template creates. A review or a threat model
% can have more than one card, so the button stays after the first card exists.

secdeva_test_failure(Title, "planned evidence has no create button") :-
    secdeva_test_activity("Test project", Title, Control),
    field(Control, "base/fieldTypes/identifier", ControlIdentifier),
    secdeva_evidence(ControlIdentifier, EvidenceIdentifier, _),
    not secdeva_test_registerIdentifier(EvidenceIdentifier),
    not secdeva_activityCreate(Control, EvidenceIdentifier, _, _, _).

secdeva_test_registerIdentifier(Identifier) :-
    secdeva_register(Register),
    field(Register, "base/fieldTypes/identifier", Identifier).

secdeva_test_failure("Manage development tools", "existing evidence has no create button") :-
    secdeva_test_activity("Test project", "Manage development tools", Control),
    not secdeva_activityCreate(Control, "secdeva_document_development-tools", _, _, _).

secdeva_test_failure(Title, "a create button is for evidence that the activity does not plan") :-
    secdeva_activityCreate(Control, EvidenceIdentifier, _, _, _),
    field(Control, "base/fieldTypes/identifier", ControlIdentifier),
    not secdeva_evidence(ControlIdentifier, EvidenceIdentifier, _),
    field(Control, "title", Title).

secdeva_test_failure(Title, "a create button puts the card in another project") :-
    secdeva_activityCreate(Control, _, _, _, Phase),
    secdeva_closestProject(Control, Project),
    not secdeva_closestProject(Phase, Project),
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

secdeva_test_failure(Assessment, "the assessment has no tone") :-
    field(("base/fieldTypes/assessment", Assessment), "enumDisplayValue", _),
    not secdeva_assessmentTone(Assessment, _).

secdeva_test_failure(Assessment, "the assessment has more than one tone") :-
    secdeva_assessmentTone(Assessment, T1),
    secdeva_assessmentTone(Assessment, T2),
    T1 != T2.

% The tree
%
% The phase registers under the internal controls register are hidden in the
% tree, and so are the activities in them. The internal controls register stays,
% because users scope the activities on it. The evidence of an activity is
% hidden too, for example the development tools document DT3. Other registers
% and threat models stay. No phase page is hidden, and each phase keeps its
% progress.

secdeva_test_failure(Title, "a phase register is shown in the tree") :-
    secdeva_copyProgressMetric(Identifier, _),
    field(Register, "base/fieldTypes/identifier", Identifier),
    secdeva_closestProject(Register, Project),
    field(Project, "title", "Test project"),
    not hiddenInTreeView(Register),
    field(Register, "title", Title).

secdeva_test_failure(Title, "an activity is shown in the tree") :-
    secdeva_test_activity("Test project", Title, Control),
    not hiddenInTreeView(Control).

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

secdeva_test_failure(Title, "a phase is hidden in the tree") :-
    secdeva_test_phasePage(Phase, Title),
    hiddenInTreeView(Phase).

secdeva_test_failure(Title, "a phase with activities on the adoption step has no progress") :-
    secdeva_test_phasePage(Phase, Title),
    field(Phase, "base/fieldTypes/identifier", PhaseIdentifier),
    secdeva_copyProgressMetric(RegisterIdentifier, PhaseIdentifier),
    field(Register, "base/fieldTypes/identifier", RegisterIdentifier),
    secdeva_closestProject(Register, Project),
    secdeva_closestProject(Phase, Project),
    ancestor(Control, Register),
    secdeva_activity(Control),
    not base_greaterAdoptionStep(Control, Project),
    not field(Phase, "base/fieldTypes/progress", _).

secdeva_test_phasePage(Phase, Title) :-
    secdeva_copyProgressMetric(_, Identifier),
    field(Phase, "base/fieldTypes/identifier", Identifier),
    secdeva_closestProject(Phase, Project),
    field(Project, "title", "Test project"),
    field(Phase, "title", Title).

result((Subject, Reason)) :- secdeva_test_failure(Subject, Reason).

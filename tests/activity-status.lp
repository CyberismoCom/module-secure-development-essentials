%* Assertion tests for the activity status (secdeva/calculations/activityStatus)

Run from the project root:

    cyberismo calc run tests/activity-status.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are the activities of "Test content" > "Test project" and
"Layered test project". The tests find them by the titles of the project and
the activity.

The tests cover:
- the activities of a security project,
- the status and the explanation of each piece of counted evidence, and the
  earlier evidence that does not count,
- the register items that fail policy checks, for the risk register, and the
  limit of five failed items for each register in the lists of the reports,
- the planned evidence that is missing, and the template to create it,
- a planned register that is empty, which is not evidence yet, but has a
  status row with the assessment of the register and is not missing, a
  register whose only item is archived, and closed items that count or not,
- the tone of each assessment value,
- the tree, which hides the phase registers with their activities, in both
  layouts of a project, and the evidence of the same project, but not the other registers, the threat
  models, evidence with cards that users work in, a phase register with a
  subproject, or the phases. Synthetic cards cover the cases that the test
  project does not have.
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
% Each internal control card of a security project is an activity.

secdeva_test_failure("Test project", "the project has no activities") :-
    not secdeva_test_activity("Test project", _, _).

% Status of the evidence
%
% Each piece of evidence that is linked to an activity is either counted, with exactly one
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
% failed check.

secdeva_test_expectedRiskFailure("ARL1 High initial risk, no controls",
    "Controls must be identified unless risk level is acceptable").
secdeva_test_expectedRiskFailure("ARL4 Accepted with residual risk above the acceptable level",
    "Risks can only be accepted if the risk level is acceptable").

secdeva_test_failure(RiskTitle, "the failing risk is not named in the activity") :-
    secdeva_test_expectedRiskFailure(RiskTitle, CheckTitle),
    secdeva_test_activity("Test project", "Manage high-level risks", Control),
    secdeva_test_card(RiskTitle, Risk),
    not secdeva_activityItemFailure(Control, _, Risk, CheckTitle, _).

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

% A planned register is evidence only when it has an item. The empty register
% "Technology assessments" of the test project is not linked, so the activity
% "Manage third-party technologies", which has no other evidence, is not
% started. The status block still shows the register with its next action, and
% does not list it as missing. The register "Risks" has items and stays linked.

secdeva_test_failure(Title, "an empty planned register is linked as evidence") :-
    secdeva_emptyRegister(Register),
    link(Register, _, "ismsa/linkTypes/evidences"),
    field(Register, "title", Title).

secdeva_test_failure("Manage third-party technologies", "the activity with an empty register is not 'Not started'") :-
    secdeva_test_activity("Test project", "Manage third-party technologies", Control),
    not field(Control, "base/fieldTypes/assessment", "notStarted").

secdeva_test_failure("Technology assessments", "the empty register has no status row") :-
    secdeva_test_activity("Test project", "Manage third-party technologies", Control),
    not secdeva_activityEvidence(Control, _, "open", _).

secdeva_test_failure("Technology assessments", "the empty register is listed as missing") :-
    secdeva_test_activity("Test project", "Manage third-party technologies", Control),
    secdeva_activityMissingEvidence(Control, "secdeva_register_technology-assessments", _).

% An archived item does not count. AS4 is the only item of the register
% "Technology assessments" of the layered test project, so that register is
% empty, not linked, and "open", and its failed checks do not count.

secdeva_test_failure("AS4 Archived technology assessment, the only item of its register", "the fixture is missing") :-
    not secdeva_test_card("AS4 Archived technology assessment, the only item of its register", _).

secdeva_test_failure("AS4 Archived technology assessment, the only item of its register", "a register with only an archived item is not empty") :-
    secdeva_test_card("AS4 Archived technology assessment, the only item of its register", Item),
    parent(Item, Register),
    not secdeva_emptyRegister(Register).

secdeva_test_failure("AS4 Archived technology assessment, the only item of its register", "a register with only an archived item is not 'open'") :-
    secdeva_test_card("AS4 Archived technology assessment, the only item of its register", Item),
    parent(Item, Register),
    not field(Register, "base/fieldTypes/assessment", "open").

secdeva_test_failure("AS4 Archived technology assessment, the only item of its register", "a register with only an archived item is 'notOk'") :-
    secdeva_test_card("AS4 Archived technology assessment, the only item of its register", Item),
    parent(Item, Register),
    field(Register, "base/fieldTypes/assessment", "notOk").

secdeva_test_failure("AS4 Archived technology assessment, the only item of its register", "an archived item is a register item") :-
    secdeva_test_card("AS4 Archived technology assessment, the only item of its register", Item),
    secdeva_registerItem(Item, _).

secdeva_test_failure("Manage third-party technologies", "the activity with only an archived item is not 'Not started'") :-
    secdeva_test_activity("Layered test project", "Manage third-party technologies", Control),
    not field(Control, "base/fieldTypes/assessment", "notStarted").

secdeva_test_failure("Risks", "a register with items is not linked as evidence") :-
    secdeva_test_activity("Test project", "Manage high-level risks", Control),
    secdeva_closestProject(Control, Project),
    field(Register, "base/fieldTypes/identifier", "secdeva_register_risks"),
    secdeva_closestProject(Register, Project),
    not link(Register, Control, "ismsa/linkTypes/evidences").

% Each piece of planned evidence of an activity has a create button on the activity page,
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
% Each value of the assessment field has exactly one tone, the one that the
% content styles of the app use for it.

secdeva_test_expectedTone("notOk", "danger").
secdeva_test_expectedTone("inProgress", "warning").
secdeva_test_expectedTone("notStarted", "neutral").
secdeva_test_expectedTone("open", "neutral").
secdeva_test_expectedTone("ok", "success").
secdeva_test_expectedTone("notApplicable", "neutral").

secdeva_test_failure(Assessment, "the assessment has the wrong tone") :-
    secdeva_test_expectedTone(Assessment, Tone),
    not secdeva_assessmentTone(Assessment, Tone).

secdeva_test_failure(Assessment, "the assessment has no tone") :-
    field(("base/fieldTypes/assessment", Assessment), "enumDisplayValue", _),
    not secdeva_assessmentTone(Assessment, _).

secdeva_test_failure(Assessment, "the assessment has more than one tone") :-
    secdeva_assessmentTone(Assessment, T1),
    secdeva_assessmentTone(Assessment, T2),
    T1 != T2.

% The tree
%
% The phase registers are hidden in the tree, and so are the activities in
% them. "Test project" has the earlier layout, with the phase registers under
% the Activities register. "Layered test project" has the layout of the
% template, with each phase register under its phase. The Activities register stays,
% because users decide on it which activities are needed. The reviews and documents that are
% evidence of an activity are hidden too, for example the competence review AS2.
% Evidence with cards that users work in stays, for example the development
% tools document DT3 with its tools. Other registers and threat models stay. No
% phase page is hidden, and each phase keeps its progress.

secdeva_test_failure(Title, "a phase register is shown in the tree") :-
    secdeva_copyProgressMetric(Identifier, _),
    field(Register, "base/fieldTypes/identifier", Identifier),
    secdeva_closestProject(Register, Project),
    secdeva_test_layout(ProjectTitle),
    field(Project, "title", ProjectTitle),
    not hiddenInTreeView(Register),
    field(Register, "title", Title).

secdeva_test_failure(Title, "an activity is shown in the tree") :-
    secdeva_test_layout(ProjectTitle),
    secdeva_test_activity(ProjectTitle, Title, Control),
    not hiddenInTreeView(Control).

secdeva_test_layout("Test project").
secdeva_test_layout("Layered test project").

% The fixtures have the two layouts.

secdeva_test_failure(Title, "the phase registers are not under the Activities register") :-
    Title = "Test project",
    field(Project, "title", Title),
    secdeva_copyProgressMetric(Identifier, _),
    field(Register, "base/fieldTypes/identifier", Identifier),
    secdeva_closestProject(Register, Project),
    parent(Register, Parent),
    not base_projectCardType(Parent, "secdeva/cardTypes/internalControlRegister").

secdeva_test_failure(Title, "a phase register is not under its phase") :-
    secdeva_test_newLayout(Title, Project),
    secdeva_copyProgressMetric(Identifier, PhaseIdentifier),
    field(Register, "base/fieldTypes/identifier", Identifier),
    ancestor(Register, Project),
    parent(Register, Parent),
    not field(Parent, "base/fieldTypes/identifier", PhaseIdentifier).

secdeva_test_failure(Title, "a phase register under its phase is not titled Activities") :-
    secdeva_test_newLayout(Title, Project),
    secdeva_copyProgressMetric(Identifier, _),
    field(Register, "base/fieldTypes/identifier", Identifier),
    ancestor(Register, Project),
    not field(Register, "title", "Activities").

% The new layout: the layered test project, and the security project of the
% project2 template.

secdeva_test_newLayout(Title, Project) :-
    Title = "Layered test project",
    field(Project, "title", Title),
    secdeva_project2(Project).
secdeva_test_newLayout("project2 template", secdeva_hfh3g4u2).

secdeva_test_failure(Title, "the activities of a phase are missing") :-
    secdeva_test_newLayout(Title, Project),
    Title != "project2 template",
    secdeva_copyProgressMetric(_, PhaseIdentifier),
    field(Phase, "base/fieldTypes/identifier", PhaseIdentifier),
    secdeva_closestProject(Phase, Project),
    not secdeva_projectControlPhase(Project, _, Phase, _).

secdeva_test_failure(Title, "the evidence is shown in the tree") :-
    secdeva_test_hiddenEvidence(Title),
    secdeva_test_card(Title, Card),
    not hiddenInTreeView(Card).

secdeva_test_hiddenEvidence("AS2 Later competence review that passed").

secdeva_test_failure(Title, "the fixture is missing") :-
    secdeva_test_hiddenEvidence(Title),
    not secdeva_test_card(Title, _).

secdeva_test_failure(Title, "evidence with cards that users work in is hidden in the tree") :-
    Title = "DT3 Development tools document with a complete tool and an archived tool",
    secdeva_test_card(Title, Card),
    hiddenInTreeView(Card).

% A synthetic project for the cases that the test project does not have:
%
% - a phase register with a subproject stays in the tree, so that the tree
%   shows the subproject,
% - a register under the Activities register that is not a phase
%   register stays,
% - a review of another project that is linked as evidence stays in the tree
%   of its own project,
% - a review of the same project, with a review task, is hidden,
% - a phase register under its phase is hidden, but a phase register under
%   another phase, another register under a phase, and the phase stay.

secdeva_test_synthetic(tree_project, "secdeva/cardTypes/project2", none).
secdeva_test_synthetic(tree_controls, "secdeva/cardTypes/internalControlRegister", tree_project).
secdeva_test_synthetic(tree_foundation, "ismsa/cardTypes/register", tree_controls).
secdeva_test_synthetic(tree_subproject, "secdeva/cardTypes/project2", tree_foundation).
secdeva_test_synthetic(tree_design, "ismsa/cardTypes/register", tree_controls).
secdeva_test_synthetic(tree_other, "ismsa/cardTypes/register", tree_controls).
secdeva_test_synthetic(tree_control, "ismsa/cardTypes/internalControl", tree_design).
secdeva_test_synthetic(tree_review, "base/cardTypes/review", tree_project).
secdeva_test_synthetic(tree_reviewTask, "base/cardTypes/reviewTask", tree_review).
secdeva_test_synthetic(tree_otherProject, "secdeva/cardTypes/project2", none).
secdeva_test_synthetic(tree_otherReview, "base/cardTypes/review", tree_otherProject).
secdeva_test_synthetic(tree_phase, "secdeva/cardTypes/phase", tree_project).
secdeva_test_synthetic(tree_activities, "ismsa/cardTypes/register", tree_phase).
secdeva_test_synthetic(tree_wrongActivities, "ismsa/cardTypes/register", tree_phase).
secdeva_test_synthetic(tree_phaseOther, "ismsa/cardTypes/register", tree_phase).

projectCard(Card) :- secdeva_test_synthetic(Card, _, _).
field(Card, "cardType", Type) :- secdeva_test_synthetic(Card, Type, _).
field(Card, "title", Card) :- secdeva_test_synthetic(Card, _, _).
parent(Card, Parent) :- secdeva_test_synthetic(Card, _, Parent), Parent != none.
field(tree_foundation, "base/fieldTypes/identifier", "secdeva_register_foundation-controls").
field(tree_design, "base/fieldTypes/identifier", "secdeva_register_design-controls").
field(tree_other, "base/fieldTypes/identifier", "secdeva_test_other-register").
field(tree_phase, "base/fieldTypes/identifier", "secdeva_phase_verification").
field(tree_activities, "base/fieldTypes/identifier", "secdeva_register_verification-controls").
field(tree_wrongActivities, "base/fieldTypes/identifier", "secdeva_register_releases-controls").
field(tree_phaseOther, "base/fieldTypes/identifier", "secdeva_test_other-register").
link(tree_review, tree_control, "ismsa/linkTypes/evidences").
link(tree_otherReview, tree_control, "ismsa/linkTypes/evidences").

% The reviews of the synthetic activity have no assessment. Each review gets a
% status row without an assessment.

secdeva_test_failure(Review, "evidence without an assessment has no status row") :-
    link(Review, tree_control, "ismsa/linkTypes/evidences"),
    secdeva_closestProject(Review, tree_project),
    not secdeva_activityEvidence(tree_control, Review, "", "").

secdeva_test_failure(tree_foundation, "a phase register with a subproject is hidden in the tree") :-
    hiddenInTreeView(tree_foundation).
secdeva_test_failure(tree_design, "a phase register is shown in the tree") :-
    not hiddenInTreeView(tree_design).
secdeva_test_failure(tree_other, "a register that is not a phase register is hidden in the tree") :-
    hiddenInTreeView(tree_other).
secdeva_test_failure(tree_activities, "a phase register under its phase is shown in the tree") :-
    not hiddenInTreeView(tree_activities).
secdeva_test_failure(tree_wrongActivities, "a phase register under another phase is hidden in the tree") :-
    hiddenInTreeView(tree_wrongActivities).
secdeva_test_failure(tree_phaseOther, "a register under a phase that is not a phase register is hidden in the tree") :-
    hiddenInTreeView(tree_phaseOther).
secdeva_test_failure(tree_phase, "a phase is hidden in the tree") :-
    hiddenInTreeView(tree_phase).
secdeva_test_failure(tree_otherReview, "evidence of another project is hidden in the tree") :-
    hiddenInTreeView(tree_otherReview).
secdeva_test_failure(tree_review, "the evidence is shown in the tree") :-
    not hiddenInTreeView(tree_review).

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

% The next action for evidence. Evidence that is not OK yet has exactly one next
% action, when its card type has one. Evidence that is OK has none.

secdeva_test_actionType("base/cardTypes/review").
secdeva_test_actionType("base/cardTypes/controlledDocument").
secdeva_test_actionType("secdeva/cardTypes/threatModel").

secdeva_test_hasActionType(Evidence) :-
    base_projectCardType(Evidence, Type),
    secdeva_test_actionType(Type).
secdeva_test_hasActionType(Evidence) :-
    secdeva_register(Evidence).

secdeva_test_failure(Title, "evidence that is not OK has no next action") :-
    secdeva_activityEvidence(_, Evidence, Assessment, _),
    secdeva_test_activeAssessment(Assessment),
    secdeva_test_hasActionType(Evidence),
    not secdeva_activityItemFailure(_, Evidence, _, _, _),
    not secdeva_evidenceNextAction(Evidence, _),
    field(Evidence, "title", Title).

secdeva_test_activeAssessment(Assessment) :-
    secdeva_assessmentOrder(Assessment, _),
    not secdeva_projectStepDoneValue(Assessment).

secdeva_test_failure(Title, "evidence that is OK has a next action") :-
    secdeva_activityEvidence(_, Evidence, "ok", _),
    secdeva_evidenceNextAction(Evidence, _),
    field(Evidence, "title", Title).

secdeva_test_failure(Title, "evidence has more than one next action") :-
    secdeva_evidenceNextAction(Evidence, Text1),
    secdeva_evidenceNextAction(Evidence, Text2),
    Text1 < Text2,
    field(Evidence, "title", Title).

secdeva_test_failure("AS1", "the failed review does not ask for a new review") :-
    secdeva_test_card("AS1 Earlier competence review that failed", Review),
    not secdeva_evidenceNextAction(Review, "Fix what the review found, and then create a new review.").

% Synthetic evidence in each state that has a next action

secdeva_test_synthetic(next_review, "base/cardTypes/review", none).
secdeva_test_synthetic(next_document, "base/cardTypes/controlledDocument", none).
secdeva_test_synthetic(next_register, "secdeva/cardTypes/register", none).
field(next_review, "workflowState", "Draft").
field(next_document, "workflowState", "Draft").

% A draft review with a policy check failure still has only one next action.
policyCheckFailure(next_review, "Test", "Test check", "Test message").

secdeva_test_expectedAction(next_review, "Do the review, and then mark it as passed or failed.").
secdeva_test_expectedAction(next_document, "Write the document, and then approve it.").
secdeva_test_expectedAction(next_register, "Add items to the list.").

secdeva_test_failure(Card, "the evidence does not have the expected next action") :-
    secdeva_test_expectedAction(Card, Text),
    not secdeva_evidenceNextAction(Card, Text).

result((Subject, Reason)) :- secdeva_test_failure(Subject, Reason).

% The lists of failed register items. A synthetic register has seven failed
% items. Item f fails two checks. The reports list the first five items in the
% order of their titles, and a link gives the number of the other two.

secdeva_test_limitItem(a; b; c; d; e; f; g).
secdeva_activityItemFailure(limit_control, limit_register, Item, "Check", "Message") :-
    secdeva_test_limitItem(Item).
secdeva_activityItemFailure(limit_control, limit_register, f, "Other check", "Message").
field(Item, "title", Item) :- secdeva_test_limitItem(Item).

secdeva_test_listedLimitItem(a; b; c; d; e).

secdeva_test_failure(Item, "a failed item in the first five is not listed") :-
    secdeva_test_listedLimitItem(Item),
    not secdeva_activityListedFailedItem(limit_control, limit_register, Item).
secdeva_test_failure(Item, "a failed item after the first five is listed") :-
    secdeva_activityListedFailedItem(limit_control, limit_register, Item),
    not secdeva_test_listedLimitItem(Item).
secdeva_test_failure(limit_register, "the link does not give the number of the other two items") :-
    not secdeva_activityMoreFailedItems(limit_control, limit_register, 2).
secdeva_test_failure(f, "the number of failed checks of an item is not two") :-
    not secdeva_activityFailedItem(limit_control, limit_register, f, 2).

% Closed register items that do not count
%
% Synthetic registers cover the closed states of items. A risk closed as a
% duplicate or as not applicable, a requirement closed as rejected, and an
% assessed security requirement that is not needed do not count, so a register
% with only such items is empty. A risk closed as
% accepted, a requirement closed as verified, and an approved technology
% assessment are real records, so their registers are not empty.

secdeva_test_closedItem(closed_duplicate_register, closed_duplicate_item, "Closed as duplicate").
secdeva_test_closedItem(closed_not_applicable_register, closed_not_applicable_item, "Closed as not applicable").
secdeva_test_closedItem(closed_accepted_register, closed_accepted_item, "Closed as accepted").
secdeva_test_closedItem(closed_rejected_register, closed_rejected_item, "Closed as rejected").
secdeva_test_closedItem(not_needed_register, not_needed_item, "Not needed").
secdeva_test_closedItem(closed_verified_register, closed_verified_item, "Closed as verified").
secdeva_test_closedItem(approved_register, approved_item, "Approved").

base_projectCardType(Register, "secdeva/cardTypes/riskRegister") :- secdeva_test_closedItem(Register, _, _).
secdeva_registerMember(Item, Register) :- secdeva_test_closedItem(Register, Item, _).
field(Item, "workflowState", State) :- secdeva_test_closedItem(_, Item, State).

secdeva_test_emptyRegister(closed_duplicate_register; closed_not_applicable_register; closed_rejected_register; not_needed_register).

secdeva_test_failure(Register, "a register with only items that do not count is not empty") :-
    secdeva_test_emptyRegister(Register),
    not secdeva_emptyRegister(Register).

secdeva_test_failure(Register, "a register with a real closed item is empty") :-
    secdeva_test_closedItem(Register, _, _),
    not secdeva_test_emptyRegister(Register),
    secdeva_emptyRegister(Register).

% The status row of an empty register has the assessment and the explanation of
% the register.

secdeva_test_failure(Title, "the status row of an empty register does not have the assessment of the register") :-
    secdeva_activityPendingEvidence(Control, Register),
    secdeva_activityEvidence(Control, Register, Assessment, _),
    not field(Register, "base/fieldTypes/assessment", Assessment),
    field(Register, "title", Title).

% The explanation of an empty register says that it has no items that apply, so
% that it does not contradict a list that shows archived or closed items.

secdeva_test_failure(Register, "an empty register does not say that it has no items that apply") :-
    secdeva_test_emptyRegister(Register),
    not field(Register, "base/fieldTypes/assessmentExplanation", "The register has no items that apply yet").

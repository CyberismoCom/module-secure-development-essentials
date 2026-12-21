%* Assertion tests for the update of a development project to the current
template (secdeva/calculations/projectUpdate)

Run from the project root:

    cyberismo calc run tests/project-update.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are "Test content" > "Test project", which has the earlier layout
of the phase registers, and "Layered test project", which has the layout of
the template. Both have the earlier project card, the pages "Getting started"
and "Status & next steps", and the earliest title of the activity "Scope
secure development activities". Synthetic cards cover the other cases.

The tests cover:
- the phase registers that the button moves, and the phase of each,
- the titles that the button changes, and the titles that users changed,
- the settings that the button sets, and the values that users set,
- the project card of an earlier template, the page that keeps its text,
  and the removed pages,
- when the button shows, and when the skill is enabled.

The query of the skill (secdeva/skills/projectUpdate) finds the register card
types of the template before v1.6.1. These tests check only that such a
register does not enable the skill.

The action of the button (secdeva/reports/projectUpdate) emits
move(Register, Phase) and setField(Register, "title", "Activities") for each
secdeva_phaseRegisterToMove(Project, Register, Phase), setField(Card, "title",
Title) for each secdeva_titleToUpdate(Project, Card, Title), and
setField(Card, Field, Value) for each secdeva_fieldToSet(Project, Card, Field,
Value) of its project. For a project card of an earlier template, it also
creates a page under the project card and copies the content of the project
card to it, and then copies the content of secdeva_project2TemplateCard to
the project card and sets "Guided set-up" to false.
*%

secdeva_test_project(Title, Project) :-
    field(Project, "title", Title),
    secdeva_project2(Project).

% The phase registers
%
% Six registers move in "Test project", none in "Layered test project", and
% each moves to its own phase in the same project.

secdeva_test_moveCount(Title, N) :-
    secdeva_test_project(Title, Project),
    N = #count { Register : secdeva_phaseRegisterToMove(Project, Register, _) }.

secdeva_test_failure("Test project", "the button does not move all six phase registers") :-
    not secdeva_test_moveCount("Test project", 6).

secdeva_test_failure("Layered test project", "the button moves a phase register in a project with the layout of the template") :-
    not secdeva_test_moveCount("Layered test project", 0).

secdeva_test_failure(Title, "a phase register moves to a card that is not its phase") :-
    secdeva_phaseRegisterToMove(_, Register, Phase),
    field(Register, "base/fieldTypes/identifier", Identifier),
    secdeva_copyProgressMetric(Identifier, PhaseIdentifier),
    not field(Phase, "base/fieldTypes/identifier", PhaseIdentifier),
    field(Register, "title", Title).

secdeva_test_failure(Title, "a phase register moves to a phase of another project") :-
    secdeva_phaseRegisterToMove(Project, Register, Phase),
    not secdeva_closestProject(Phase, Project),
    field(Register, "title", Title).

secdeva_test_failure(Title, "a phase register moves under two phases") :-
    secdeva_phaseRegisterToMove(_, Register, Phase),
    secdeva_phaseRegisterToMove(_, Register, OtherPhase),
    Phase != OtherPhase,
    field(Register, "title", Title).

% The fixtures

secdeva_test_failure(Title, "the project card of the fixture is not from an earlier template") :-
    secdeva_test_fixture(Title),
    secdeva_test_project(Title, Project),
    not secdeva_projectCardOutdated(Project).

secdeva_test_failure(Title, "the fixture does not have the two removed pages") :-
    secdeva_test_fixture(Title),
    secdeva_test_project(Title, Project),
    #count { Card : secdeva_removedTemplateCard(Project, Card) } != 2.

secdeva_test_failure(Title, "the earlier title of the fixture is not updated") :-
    secdeva_test_fixture(Title),
    secdeva_test_project(Title, Project),
    not secdeva_titleToUpdate(Project, _, "Decide which activities are needed").

secdeva_test_fixture("Test project").
secdeva_test_fixture("Layered test project").

secdeva_test_failure(Title, "the button does not show") :-
    secdeva_test_fixture(Title),
    secdeva_test_project(Title, Project),
    not secdeva_projectButtonUpdate(Project).

secdeva_test_failure(Title, "the skill is not enabled for the project") :-
    secdeva_test_fixture(Title),
    secdeva_test_project(Title, Project),
    not enableSkill("secdeva/skills/projectUpdate", Project).

secdeva_test_failure("secdeva/skills/projectUpdate", "the skill is not enabled") :-
    not enableSkill("secdeva/skills/projectUpdate").

% The project2 template has the current content, so it needs no update.

secdeva_test_failure(secdeva_hfh3g4u2, "the project2 template needs an update") :-
    secdeva_projectNeedsUpdate(secdeva_hfh3g4u2).

% Synthetic projects for the cases that the fixtures do not have.
%
% upd_old is a project of an earlier template:
% - a phase register with a subproject moves, and the subproject moves with it,
% - a phase register with two phases of the same identifier does not move,
% - a phase register whose phase is in another project does not move,
% - a register that is not a phase register does not move,
% - a phase register that is not a project card, such as a card in a
%   template, does not move,
% - a title of the earlier template changes, a title that the user changed
%   stays, and a card in a template does not change,
% - an empty severity and a missing severity of the security issue register
%   are set, and a severity that the user set stays.
%
% upd_new is a project of the current template, with the field "Guided
% set-up", which needs no update. upd_types has only an old register card
% type, which does not enable the skill. upd_settings needs only the settings
% of its security issue register, so the button shows for them alone.
% upd_pages has only the old page "Getting started", which enables the skill.
% upd_card has only the project card of an earlier template, which the
% button updates. upd_after was updated by the button and still has the page
% "Earlier project description", which enables the skill until the user
% removes the page or gives it another title. upd_new has a page with another
% title, and a page with the same title deeper in the project, which do not
% enable it.

secdeva_test_synthetic(upd_old, "secdeva/cardTypes/project2", none).
secdeva_test_synthetic(upd_controls, "secdeva/cardTypes/internalControlRegister", upd_old).
secdeva_test_synthetic(upd_foundation, "ismsa/cardTypes/register", upd_controls).
secdeva_test_synthetic(upd_subproject, "secdeva/cardTypes/project2", upd_foundation).
secdeva_test_synthetic(upd_foundationPhase, "secdeva/cardTypes/phase", upd_old).
secdeva_test_synthetic(upd_design, "ismsa/cardTypes/register", upd_controls).
secdeva_test_synthetic(upd_designPhase, "secdeva/cardTypes/phase", upd_old).
secdeva_test_synthetic(upd_designPhase2, "secdeva/cardTypes/phase", upd_old).
secdeva_test_synthetic(upd_releases, "ismsa/cardTypes/register", upd_controls).
secdeva_test_synthetic(upd_otherProject, "secdeva/cardTypes/project2", none).
secdeva_test_synthetic(upd_otherReleasesPhase, "secdeva/cardTypes/phase", upd_otherProject).
secdeva_test_synthetic(upd_other, "ismsa/cardTypes/register", upd_controls).
secdeva_test_synthetic(upd_operationsPhase, "secdeva/cardTypes/phase", upd_old).
secdeva_test_synthetic(upd_renamed, "ismsa/cardTypes/internalControl", upd_design).
secdeva_test_synthetic(upd_userTitle, "ismsa/cardTypes/internalControl", upd_design).
secdeva_test_synthetic(upd_scopeRenamed, "ismsa/cardTypes/internalControl", upd_design).
secdeva_test_synthetic(upd_issues, "secdeva/cardTypes/securityIssueRegister", upd_old).
secdeva_test_synthetic(upd_userIssues, "secdeva/cardTypes/securityIssueRegister", upd_old).
secdeva_test_synthetic(upd_new, "secdeva/cardTypes/project2", none).
secdeva_test_synthetic(upd_types, "secdeva/cardTypes/project2", none).
secdeva_test_synthetic(upd_typesAssets, "secdeva/cardTypes/register", upd_types).
secdeva_test_synthetic(upd_newAssets, "secdeva/cardTypes/assetRegister", upd_new).
secdeva_test_synthetic(upd_settings, "secdeva/cardTypes/project2", none).
secdeva_test_synthetic(upd_settingsIssues, "secdeva/cardTypes/securityIssueRegister", upd_settings).
secdeva_test_synthetic(upd_pages, "secdeva/cardTypes/project2", none).
secdeva_test_synthetic(upd_gettingStarted, "secdeva/cardTypes/page", upd_pages).
secdeva_test_synthetic(upd_card, "secdeva/cardTypes/project2", none).
secdeva_test_synthetic(upd_after, "secdeva/cardTypes/project2", none).
secdeva_test_synthetic(upd_earlier, "base/cardTypes/page", upd_after).
secdeva_test_synthetic(upd_earlierElsewhere, "base/cardTypes/page", upd_newAssets).
secdeva_test_synthetic(upd_otherPage, "base/cardTypes/page", upd_new).

projectCard(Card) :- secdeva_test_synthetic(Card, _, _).
field(Card, "cardType", Type) :- secdeva_test_synthetic(Card, Type, _).
field(Card, "title", Card) :- secdeva_test_synthetic(Card, _, _), not secdeva_test_title(Card, _).
field(Card, "title", Title) :- secdeva_test_title(Card, Title).
parent(Card, Parent) :- secdeva_test_synthetic(Card, _, Parent), Parent != none.

field(upd_foundation, "base/fieldTypes/identifier", "secdeva_register_foundation-controls").
field(upd_foundationPhase, "base/fieldTypes/identifier", "secdeva_phase_foundation").
field(upd_design, "base/fieldTypes/identifier", "secdeva_register_design-controls").
field(upd_designPhase, "base/fieldTypes/identifier", "secdeva_phase_design").
field(upd_designPhase2, "base/fieldTypes/identifier", "secdeva_phase_design").
field(upd_releases, "base/fieldTypes/identifier", "secdeva_register_releases-controls").
field(upd_otherReleasesPhase, "base/fieldTypes/identifier", "secdeva_phase_releases").
field(upd_other, "base/fieldTypes/identifier", "secdeva_test_other-register").
field(upd_operationsPhase, "base/fieldTypes/identifier", "secdeva_phase_operations").
field(upd_renamed, "base/fieldTypes/identifier", "secdeva_control_3rd-party-technologies").
secdeva_test_title(upd_renamed, "Manage 3rd party technologies").
field(upd_userTitle, "base/fieldTypes/identifier", "secdeva_control_vulnerability-management").
secdeva_test_title(upd_userTitle, "Our vulnerability process").
field(upd_scopeRenamed, "base/fieldTypes/identifier", "secdeva_control_scope-secure-development-activities").
secdeva_test_title(upd_scopeRenamed, "Scope the security activities").
field(upd_issues, "secdeva/fieldTypes/acceptableSeverity", "").
field(upd_userIssues, "secdeva/fieldTypes/acceptableSeverity", "medium").
field(upd_userIssues, "secdeva/fieldTypes/deferrableSeverity", "high").
field(upd_new, "secdeva/fieldTypes/guidedSetUp", "false").
field(upd_types, "secdeva/fieldTypes/guidedSetUp", "false").
field(upd_typesAssets, "base/fieldTypes/identifier", "secdeva_register_assets").
field(upd_newAssets, "base/fieldTypes/identifier", "secdeva_register_assets").
field(upd_settings, "secdeva/fieldTypes/guidedSetUp", "false").
field(upd_pages, "secdeva/fieldTypes/guidedSetUp", "false").
field(upd_gettingStarted, "base/fieldTypes/identifier", "secdeva_getting-started").
secdeva_test_title(upd_earlier, "Earlier project description").
field(upd_after, "secdeva/fieldTypes/guidedSetUp", "false").
secdeva_test_title(upd_earlierElsewhere, "Earlier project description").

% Template cards: a phase register under the internal controls register, with
% a phase, and an activity with a title of the earlier template. They are not
% project cards.

field(upd_templateRegister, "cardType", "ismsa/cardTypes/register").
field(upd_templateRegister, "base/fieldTypes/identifier", "secdeva_register_operations-controls").
parent(upd_templateRegister, upd_controls).
field(upd_templateControl, "cardType", "ismsa/cardTypes/internalControl").
field(upd_templateControl, "base/fieldTypes/identifier", "secdeva_control_software-update-management").
field(upd_templateControl, "title", "Manage 3rd party software updates").
parent(upd_templateControl, upd_design).

secdeva_test_failure(upd_foundation, "a phase register with a subproject does not move under its phase") :-
    not secdeva_phaseRegisterToMove(upd_old, upd_foundation, upd_foundationPhase).
secdeva_test_failure(upd_subproject, "the subproject needs the update of its parent project") :-
    secdeva_phaseRegisterToMove(upd_subproject, _, _).
secdeva_test_failure(upd_design, "a phase register with two phases moves") :-
    secdeva_phaseRegisterToMove(_, upd_design, _).
secdeva_test_failure(upd_releases, "a phase register moves to a phase of another project") :-
    secdeva_phaseRegisterToMove(_, upd_releases, _).
secdeva_test_failure(upd_other, "a register that is not a phase register moves") :-
    secdeva_phaseRegisterToMove(_, upd_other, _).
secdeva_test_failure(upd_templateRegister, "a card that is not a project card moves") :-
    secdeva_phaseRegisterToMove(_, upd_templateRegister, _).

secdeva_test_failure(upd_renamed, "a title of the earlier template does not change") :-
    not secdeva_titleToUpdate(upd_old, upd_renamed, "Manage third-party technologies").
secdeva_test_failure(upd_scopeRenamed, "the title of the template before E16 does not change") :-
    not secdeva_titleToUpdate(upd_old, upd_scopeRenamed, "Decide which activities are needed").
secdeva_test_failure(upd_userTitle, "a title that the user changed changes") :-
    secdeva_titleToUpdate(_, upd_userTitle, _).
secdeva_test_failure(upd_templateControl, "the title of a card that is not a project card changes") :-
    secdeva_titleToUpdate(_, upd_templateControl, _).

secdeva_test_failure(upd_issues, "an empty severity is not set") :-
    not secdeva_fieldToSet(upd_old, upd_issues, "secdeva/fieldTypes/acceptableSeverity", "low").
secdeva_test_failure(upd_issues, "a missing severity is not set") :-
    not secdeva_fieldToSet(upd_old, upd_issues, "secdeva/fieldTypes/deferrableSeverity", "medium").
secdeva_test_failure(upd_userIssues, "a severity that the user set changes") :-
    secdeva_fieldToSet(_, upd_userIssues, _, _).
secdeva_test_failure(Card, "a field is set to two values") :-
    secdeva_fieldToSet(_, Card, Field, Value),
    secdeva_fieldToSet(_, Card, Field, OtherValue),
    Value != OtherValue.

secdeva_test_failure(upd_old, "the project card of an earlier template is not found") :-
    not secdeva_projectCardOutdated(upd_old).
secdeva_test_failure(upd_new, "a project of the current template needs an update") :-
    secdeva_projectNeedsUpdate(upd_new).
secdeva_test_failure(upd_new, "the skill is enabled for a project of the current template") :-
    enableSkill("secdeva/skills/projectUpdate", upd_new).
secdeva_test_failure(upd_types, "an old register card type alone enables the skill") :-
    enableSkill("secdeva/skills/projectUpdate", upd_types).

secdeva_test_failure(upd_settings, "the button does not show for the settings alone") :-
    not secdeva_projectButtonUpdate(upd_settings).

secdeva_test_failure(upd_pages, "the old page alone does not enable the skill") :-
    not enableSkill("secdeva/skills/projectUpdate", upd_pages).
secdeva_test_failure(upd_pages, "the button shows for the old page alone") :-
    secdeva_projectButtonUpdate(upd_pages).

secdeva_test_failure(upd_card, "the button does not show for the project card alone") :-
    not secdeva_projectButtonUpdate(upd_card).
secdeva_test_failure(upd_earlier, "the page with the earlier text of the project card is not found") :-
    not secdeva_earlierDescriptionPage(upd_after, upd_earlier).
secdeva_test_failure(upd_after, "the page with the earlier text does not enable the skill") :-
    not enableSkill("secdeva/skills/projectUpdate", upd_after).
secdeva_test_failure(upd_after, "the button shows for the page with the earlier text alone") :-
    secdeva_projectButtonUpdate(upd_after).
secdeva_test_failure(upd_earlierElsewhere, "a page that is not under the project card is the page with the earlier text") :-
    secdeva_earlierDescriptionPage(_, upd_earlierElsewhere).
secdeva_test_failure(secdeva_hfh3g4u2, "the template card of the project card is not the project card of the project2 template") :-
    secdeva_project2TemplateCard(Template),
    not field(Template, "base/fieldTypes/identifier", "secdeva_project").
secdeva_test_failure(secdeva_hfh3g4u2, "the template card of the project card is a project card") :-
    secdeva_project2TemplateCard(Template),
    projectCard(Template).
secdeva_test_failure(upd_otherPage, "another page under the project card is the page with the earlier text") :-
    secdeva_earlierDescriptionPage(_, upd_otherPage).

% Mixed projects. upd_mixed is a project2 with an old project
% (secdeva/cardTypes/project) inside it. The old project has a phase with the
% same identifier as a phase of upd_mixed, a control with an earlier title,
% the old page "Getting started", a security issue register, and a phase
% register. upd_mixed
% must not count them. upd_mixedOld is an old project with a project2 inside
% it, upd_mixedInner, which counts its own cards.
secdeva_test_synthetic(upd_mixed, "secdeva/cardTypes/project2", none).
field(upd_mixed, "secdeva/fieldTypes/guidedSetUp", "false").
secdeva_test_synthetic(upd_mixedPhase, "secdeva/cardTypes/phase", upd_mixed).
field(upd_mixedPhase, "base/fieldTypes/identifier", "secdeva_phase_design").
secdeva_test_synthetic(upd_mixedControls, "secdeva/cardTypes/internalControlRegister", upd_mixed).
secdeva_test_synthetic(upd_mixedDesign, "ismsa/cardTypes/register", upd_mixedControls).
field(upd_mixedDesign, "base/fieldTypes/identifier", "secdeva_register_design-controls").
secdeva_test_synthetic(upd_mixedOldInside, "secdeva/cardTypes/project", upd_mixed).
secdeva_test_synthetic(upd_mixedOldPhase, "secdeva/cardTypes/phase", upd_mixedOldInside).
field(upd_mixedOldPhase, "base/fieldTypes/identifier", "secdeva_phase_design").
secdeva_test_synthetic(upd_mixedOldControl, "base/cardTypes/page", upd_mixedOldPhase).
field(upd_mixedOldControl, "base/fieldTypes/identifier", "secdeva_control_3rd-party-technologies").
secdeva_test_title(upd_mixedOldControl, "Manage 3rd party technologies").
secdeva_test_synthetic(upd_mixedOldStart, "base/cardTypes/page", upd_mixedOldInside).
field(upd_mixedOldStart, "base/fieldTypes/identifier", "secdeva_getting-started").
secdeva_test_synthetic(upd_mixedOldIssues, "secdeva/cardTypes/securityIssueRegister", upd_mixedOldInside).
secdeva_test_synthetic(upd_mixedOldControls, "secdeva/cardTypes/internalControlRegister", upd_mixedOldInside).
secdeva_test_synthetic(upd_mixedOldDesign, "ismsa/cardTypes/register", upd_mixedOldControls).
field(upd_mixedOldDesign, "base/fieldTypes/identifier", "secdeva_register_design-controls").
secdeva_test_synthetic(upd_mixedOld, "secdeva/cardTypes/project", none).
secdeva_test_synthetic(upd_mixedInner, "secdeva/cardTypes/project2", upd_mixedOld).
field(upd_mixedInner, "secdeva/fieldTypes/guidedSetUp", "false").
secdeva_test_synthetic(upd_mixedInnerControl, "base/cardTypes/page", upd_mixedInner).
field(upd_mixedInnerControl, "base/fieldTypes/identifier", "secdeva_control_3rd-party-technologies").
secdeva_test_title(upd_mixedInnerControl, "Manage 3rd party technologies").

secdeva_test_failure(upd_mixedDesign, "a phase of an old project inside the project stops the move") :-
    not secdeva_phaseRegisterToMove(upd_mixed, upd_mixedDesign, upd_mixedPhase).
secdeva_test_failure(Card, "a card of an old project inside the project is updated") :-
    secdeva_titleToUpdate(upd_mixed, Card, _).
secdeva_test_failure(Register, "a register of an old project inside the project is moved") :-
    secdeva_phaseRegisterToMove(upd_mixed, Register, _),
    Register != upd_mixedDesign.
secdeva_test_failure(Card, "a card of an old project inside the project is updated") :-
    secdeva_fieldToSet(upd_mixed, Card, _, _).
secdeva_test_failure(Card, "a page of an old project inside the project is listed as an old page") :-
    secdeva_removedTemplateCard(upd_mixed, Card).
secdeva_test_failure(upd_mixedInnerControl, "a title in a project2 inside an old project is not updated") :-
    not secdeva_titleToUpdate(upd_mixedInner, upd_mixedInnerControl, _).
secdeva_test_failure(upd_mixedInnerControl, "a card of a project2 is counted in the old project around it") :-
    secdeva_titleToUpdate(upd_mixedOld, upd_mixedInnerControl, _).

result((Subject, Reason)) :- secdeva_test_failure(Subject, Reason).

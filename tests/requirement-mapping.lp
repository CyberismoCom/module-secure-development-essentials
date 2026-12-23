%* Assertion tests for the requirement mapping rules
(secdeva/calculations/requirementMapping)

Run from the project root:

    cyberismo calc run tests/requirement-mapping.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are under "Test content" > "Test project" > "Testing - requirement
mapping", and one card under "Layered test project" has the same identifier as
a part in the test project. One fixture is in the security requirement
register of the test project. The fixtures of the shared activity are under
"Test content" > "Testing - requirement mapping in a governance programme". Their
identifiers start with secdeva_test_map_.
*%

% Mapping facts, as an extension module would give them
secdeva_partOf("secdeva_test_map_part-a1", "secdeva_test_map_baseline-a").
secdeva_partOf("secdeva_test_map_part-a2", "secdeva_test_map_baseline-a").
secdeva_partOf("secdeva_test_map_part-b1", "secdeva_test_map_baseline-b").
secdeva_implements("secdeva_test_map_baseline-a", "secdeva_test_map_compliance-c", "Checklist section 1").
secdeva_partOf("secdeva_test_map_part-d1", "secdeva_test_map_baseline-d").
secdeva_implements("secdeva_test_map_part-d1", "secdeva_test_map_compliance-e", "").
secdeva_implements("secdeva_test_map_baseline-b", "secdeva_test_map_compliance-f", "").
secdeva_implements("secdeva_test_map_baseline-missing", "secdeva_test_map_compliance-f", "").
secdeva_implements("secdeva_test_map_part-a1", "secdeva_test_map_compliance-c", "").
secdeva_implements("secdeva_test_map_central-control", "secdeva_test_map_compliance-g", "").
secdeva_partOf("secdeva_test_map_part-a1", "secdeva_test_map_baseline-j").

% Test evidence, as a connector would give it. "Mapping test: part A1"
% and "Mapping test: baseline requirement B" in the test project link to the two tests
% with "evidences". The card with the same identifier as part A1 in the
% other project has no link.
externalItem(("secdeva-test", "TEST-A1")).
field(("secdeva-test", "TEST-A1"), "title", "Test that passed").
field(("secdeva-test", "TEST-A1"), "base/fieldTypes/assessment", "ok").
externalItem(("secdeva-test", "TEST-B")).
field(("secdeva-test", "TEST-B"), "title", "Test that passed").
field(("secdeva-test", "TEST-B"), "base/fieldTypes/assessment", "ok").
secdeva_test_tested("secdeva_test_map_part-a1").
secdeva_test_tested("secdeva_test_map_baseline-b").

% secdeva_test_expectLink(SourceIdentifier, DestinationIdentifier, LinkType), in the test project
secdeva_test_expectLink("secdeva_test_map_part-a1", "secdeva_test_map_baseline-a", "ismsa/linkTypes/partOfRequirement").
secdeva_test_expectLink("secdeva_test_map_part-a2", "secdeva_test_map_baseline-a", "ismsa/linkTypes/partOfRequirement").
secdeva_test_expectLink("secdeva_test_map_part-b1", "secdeva_test_map_baseline-b", "ismsa/linkTypes/partOfRequirement").
secdeva_test_expectLink("secdeva_test_map_baseline-a", "secdeva_test_map_compliance-c", "ismsa/linkTypes/implements").
secdeva_test_expectLink("secdeva_test_map_part-a1", "secdeva_test_map_compliance-c", "ismsa/linkTypes/implements").
secdeva_test_expectLink("secdeva_test_map_part-d1", "secdeva_test_map_baseline-d", "ismsa/linkTypes/partOfRequirement").
secdeva_test_expectLink("secdeva_test_map_part-d1", "secdeva_test_map_compliance-e", "ismsa/linkTypes/implements").
secdeva_test_expectLink("secdeva_test_map_baseline-b", "secdeva_test_map_compliance-f", "ismsa/linkTypes/implements").
secdeva_test_expectLink("secdeva_test_map_part-a1", "secdeva_test_map_baseline-j", "ismsa/linkTypes/partOfRequirement").

% secdeva_test_expectAssessment(Identifier, Stage, Assessment, Explanation), in the test project.
% Stage is "" for a card type that has no life cycle stage.
secdeva_test_expectAssessment("secdeva_test_map_part-a1", "ok", "ok", "The requirement has been reviewed and verified").
% Part A1 is OK, and part A2 is a draft. A2 holds baseline requirement A back.
secdeva_test_expectAssessment("secdeva_test_map_baseline-a", "verificationInProgress", "inProgress", "The requirement has been reviewed, but a verification or a part is not ready yet").
secdeva_test_expectAssessment("secdeva_test_map_baseline-b", "ok", "ok", "The requirement has been reviewed and verified").
secdeva_test_expectAssessment("secdeva_test_map_part-b1", "notApplicable", "notApplicable", "The requirement has been marked as not needed").
secdeva_test_expectAssessment("secdeva_test_map_compliance-c", "", "inProgress", "The requirement is needed, but the linked implementation is not ready yet").

% An old requirement in "Closed as rejected" is closed as not applicable. It
% does not count as a part of the baseline requirement, and it does not implement the
% compliance requirement. The baseline requirement has no other part and no verification.
secdeva_test_expectAssessment("secdeva_test_map_baseline-d", "contentReady", "inProgress", "The requirement has been reviewed, but nothing implements or verifies it yet, or the only work on it is not applicable").
secdeva_test_expectAssessment("secdeva_test_map_compliance-e", "", "notStarted", "The requirement is needed, but everything that was linked to it is not needed").

% Part A1 is OK, and it is the only part of baseline requirement J. A part that is
% OK does not verify the requirement that it is a part of. Baseline requirement J
% has no verification of its own, so it waits for one.
secdeva_test_expectAssessment("secdeva_test_map_baseline-j", "toBeVerified", "inProgress", "The parts of the requirement are done, but nothing verifies the requirement itself yet").

% Baseline requirement B is OK, and it implements compliance requirement F. A second
% baseline requirement that implements F is not in the project. F must not be OK on
% baseline requirement B alone.
secdeva_test_expectAssessment("secdeva_test_map_compliance-f", "", "notStarted", "The requirement is needed, but the planned implementation \"secdeva_test_map_baseline-missing\" is missing").

% The other compliance requirements have every mapped card, so nothing is missing
secdeva_test_failure(Id, "a mapped implementation is reported missing") :-
    secdeva_test_expectAssessment(Id, _, _, _),
    Id != "secdeva_test_map_compliance-f",
    secdeva_test_mapCard(Id, Card),
    ismsa_missingImplementation(Card, _).

% The review of a requirement is optional in ismsa. The fixtures above have the
% field "Requirement review" overridden with "Four roles". This fixture is in
% the security requirement register of the test project, which has the value
% "Four roles", and the fixture has no override.
secdeva_test_expectAssessment("secdeva_test_map_register-review", "notStarted", "notStarted", "The requirement is needed, but no review role has answered yet").

secdeva_test_failure("secdeva_test_map_register-review", "the requirement review does not come from the register") :-
    secdeva_test_mapCard("secdeva_test_map_register-review", Card),
    not fieldCalculated(Card, "ismsa/fieldTypes/requirementReview", "fourRoles").

secdeva_test_failure("secdeva_test_map_register-review", "the fixture has an override of the requirement review") :-
    secdeva_test_mapCard("secdeva_test_map_register-review", Card),
    fieldOverride(Card, "ismsa/fieldTypes/requirementReview", _).


secdeva_test_mapProject(Project) :-
    projectCard(Project),
    field(Project, "title", "Test project"),
    base_projectCardType(Project, "secdeva/cardTypes/project2").

secdeva_test_mapCard(Id, Card) :-
    secdeva_test_mapProject(Project),
    secdeva_closestProject(Card, Project),
    field(Card, "base/fieldTypes/identifier", Id).

secdeva_test_failure(@concatenate(Source, " -> ", Destination), "link missing") :-
    secdeva_test_expectLink(Source, Destination, LinkType),
    not secdeva_test_linked(Source, Destination, LinkType).

secdeva_test_linked(Source, Destination, LinkType) :-
    secdeva_test_expectLink(Source, Destination, LinkType),
    secdeva_test_mapCard(Source, SourceCard),
    secdeva_test_mapCard(Destination, DestinationCard),
    link(SourceCard, DestinationCard, LinkType).

% The card in another project that has the identifier of part A1 must not
% be a part of a baseline requirement or implement a compliance requirement of the test project
secdeva_test_failure(Id, "linked across projects") :-
    secdeva_test_mapProject(Project),
    field(Card, "base/fieldTypes/identifier", Id),
    secdeva_closestProject(Card, OtherProject),
    OtherProject != Project,
    link(Card, Destination, ("ismsa/linkTypes/partOfRequirement"; "ismsa/linkTypes/implements")),
    secdeva_closestProject(Destination, Project).

% Without that card, the assertion above cannot fail
secdeva_test_otherProjectCard :-
    secdeva_test_mapProject(Project),
    field(Card, "base/fieldTypes/identifier", "secdeva_test_map_part-a1"),
    secdeva_closestProject(Card, OtherProject),
    OtherProject != Project.

secdeva_test_failure("secdeva_test_map_part-a1", "fixture in another project missing") :-
    not secdeva_test_otherProjectCard.

% A central control is in the ISMS home and not in a development project. It
% implements the compliance requirement of the project in the same home, and
% nothing is reported as missing.
secdeva_test_centralControlLinked :-
    field(Control, "base/fieldTypes/identifier", "secdeva_test_map_central-control"),
    field(Requirement, "base/fieldTypes/identifier", "secdeva_test_map_compliance-g"),
    link(Control, Requirement, "ismsa/linkTypes/implements").

secdeva_test_failure("secdeva_test_map_central-control -> secdeva_test_map_compliance-g", "link missing") :-
    not secdeva_test_centralControlLinked.

secdeva_test_failure("secdeva_test_map_compliance-g", "a mapped implementation is reported missing") :-
    field(Requirement, "base/fieldTypes/identifier", "secdeva_test_map_compliance-g"),
    ismsa_missingImplementation(Requirement, _).

secdeva_test_failure(Id, @concatenate("stage is not ", Expected)) :-
    secdeva_test_expectAssessment(Id, Expected, _, _),
    Expected != "",
    secdeva_test_mapCard(Id, Card),
    not field(Card, "ismsa/fieldTypes/securityRequirementStage", Expected).

secdeva_test_failure(Id, "fixture missing") :-
    secdeva_test_expectAssessment(Id, _, _, _),
    not secdeva_test_mapCard(Id, _).

secdeva_test_failure(Id, @concatenate("assessment is not ", Expected)) :-
    secdeva_test_expectAssessment(Id, _, Expected, _),
    not secdeva_test_assessed(Id, Expected).

secdeva_test_assessed(Id, Expected) :-
    secdeva_test_expectAssessment(Id, _, Expected, _),
    secdeva_test_mapCard(Id, Card),
    field(Card, "base/fieldTypes/assessment", Expected).

secdeva_test_failure(Id, @concatenate("explanation is not: ", Expected)) :-
    secdeva_test_expectAssessment(Id, _, _, Expected),
    secdeva_test_mapCard(Id, Card),
    not field(Card, "base/fieldTypes/assessmentExplanation", Expected).

% The test evidence is linked to a card in the test project, so the card with
% the same identifier in another project must stay unverified
secdeva_test_failure(Id, "test evidence reached another project") :-
    secdeva_test_mapProject(Project),
    secdeva_test_tested(Id),
    field(Card, "base/fieldTypes/identifier", Id),
    secdeva_closestProject(Card, OtherProject),
    OtherProject != Project,
    not field(Card, "ismsa/fieldTypes/securityRequirementStage", "contentReady").

% No fixture may fail a policy check, for example for a missing review record.
% One fixture of tests/requirement-review-setting.lp fails the check of the
% review setting on purpose.
secdeva_test_failure(Id, @concatenate("policy check failed: ", Title)) :-
    field(Card, "base/fieldTypes/identifier", Id),
    field(Card, "cardType", "ismsa/cardTypes/assessedSecurityRequirement"),
    secdeva_closestProject(Card, _),
    base_policyCheckFailure(Card, _, Title, _),
    Title != "Requirement review differs from the register".

%
% A governance programme in another workspace (E21)
%
% The test content has two governance programmes, so no security project at the
% root is linked to a programme automatically. The fixtures are under "Test
% content" > "Mapping test: project with a programme in another workspace" and
% "Mapping test: project with the programme in this workspace". The shared
% activity of the test is a programme implementation, as an extension module
% would say.
%

ismsa_programmeImplementation("secdeva_test_map_central-control").
secdeva_implements("secdeva_test_map_central-control", "secdeva_test_map_compliance-h", "").
secdeva_implements("secdeva_test_map_central-control", "secdeva_test_map_compliance-i", "").
secdeva_implements("secdeva_test_map_task-i", "secdeva_test_map_compliance-i", "").

secdeva_test_externalProject(Project) :-
    projectCard(Project),
    field(Project, "title", "Mapping test: project with a programme in another workspace").

secdeva_test_hereProject(Project) :-
    projectCard(Project),
    field(Project, "title", "Mapping test: project with the programme in this workspace").

% secdeva_test_expectExternal(Identifier, Assessment, Explanation, Whole)
secdeva_test_expectExternal("secdeva_test_map_compliance-h", "open", "The requirement is needed. The governance programme in another workspace assesses it", yes).
secdeva_test_expectExternal("secdeva_test_map_compliance-i", "notStarted", "The requirement is needed, but nothing that implements it has started yet. The governance programme in another workspace assesses the rest", no).

% A card of the legacy project below also has the external project as a
% closest project. Its tests are separate.

secdeva_test_externalCard(Id, Card) :-
    secdeva_test_externalProject(Project),
    secdeva_closestProject(Card, Project),
    not secdeva_test_legacyH(Card),
    field(Card, "base/fieldTypes/identifier", Id).

secdeva_test_failure(Id, "fixture missing") :-
    secdeva_test_expectExternal(Id, _, _, _),
    not secdeva_test_externalCard(Id, _).

secdeva_test_failure(Id, @concatenate("assessment is not ", Expected)) :-
    secdeva_test_expectExternal(Id, Expected, _, _),
    secdeva_test_externalCard(Id, Card),
    not field(Card, "base/fieldTypes/assessment", Expected).

secdeva_test_failure(Id, @concatenate("explanation is not: ", Expected)) :-
    secdeva_test_expectExternal(Id, _, Expected, _),
    secdeva_test_externalCard(Id, Card),
    not field(Card, "base/fieldTypes/assessmentExplanation", Expected).

secdeva_test_failure(Id, "the shared activity is not external") :-
    secdeva_test_expectExternal(Id, _, _, _),
    secdeva_test_externalCard(Id, Card),
    not ismsa_externalImplementation(Card, "secdeva_test_map_central-control").

secdeva_test_failure(Id, "a mapped implementation is reported missing") :-
    secdeva_test_expectExternal(Id, _, _, _),
    secdeva_test_externalCard(Id, Card),
    ismsa_missingImplementation(Card, _).

secdeva_test_failure(Id, "external as a whole is wrong") :-
    secdeva_test_expectExternal(Id, _, _, yes),
    secdeva_test_externalCard(Id, Card),
    not ismsa_assessedRequirementWhollyExternal(Card).

secdeva_test_failure(Id, "external as a whole is wrong") :-
    secdeva_test_expectExternal(Id, _, _, no),
    secdeva_test_externalCard(Id, Card),
    ismsa_assessedRequirementWhollyExternal(Card).

secdeva_test_failure("secdeva_test_map_task-i -> secdeva_test_map_compliance-i", "link missing") :-
    secdeva_test_externalCard("secdeva_test_map_task-i", Task),
    secdeva_test_externalCard("secdeva_test_map_compliance-i", Requirement),
    not link(Task, Requirement, "ismsa/linkTypes/implements").

% The planned controls of ismsa are in the programme too. A NIS2 requirement in
% the project, or in the project inside it, has its planned controls in the
% programme in another workspace: they are external, not missing, and the other
% workspace assesses all of the requirement.

% secdeva_test_nis2(Identifier, PlannedControl)
secdeva_test_nis2("ismsa_nis2_art-23", "ismsa_control_contact-with-authorities").
secdeva_test_nis2("ismsa_nis2_art-23", "ismsa_control_notify-about-vulnerabilities-and-incidents").
secdeva_test_nis2("ismsa_nis2_art-20-2", "ismsa_control_training-and-awareness").

secdeva_test_nis2Card(Id, Card) :-
    secdeva_test_nis2(Id, _),
    secdeva_test_externalProject(Project),
    ancestor(Card, Project),
    field(Card, "base/fieldTypes/identifier", Id).

secdeva_test_failure(Id, "fixture missing") :-
    secdeva_test_nis2(Id, _),
    not secdeva_test_nis2Card(Id, _).

secdeva_test_failure(Id, @concatenate("planned control is not external: ", Control)) :-
    secdeva_test_nis2(Id, Control),
    secdeva_test_nis2Card(Id, Card),
    not ismsa_externalImplementation(Card, Control).

secdeva_test_failure(Id, "a planned control is reported missing") :-
    secdeva_test_nis2Card(Id, Card),
    ismsa_missingImplementation(Card, _).

secdeva_test_failure(Id, "not external as a whole") :-
    secdeva_test_nis2Card(Id, Card),
    not ismsa_assessedRequirementWhollyExternal(Card).

secdeva_test_failure(Id, "assessment is not open") :-
    secdeva_test_nis2Card(Id, Card),
    not field(Card, "base/fieldTypes/assessment", "open").

% With several programmes, no project is linked automatically, and a project
% that is in no programme and has no answer gets a notification. Only the
% legacy project below has a link, which a user made.

secdeva_test_failure(Project, "linked to a programme automatically") :-
    link(Project, _, "ismsa/linkTypes/governedBy"),
    not field(Project, "title", "Mapping test: legacy project linked to the second programme, inside the project with a programme in another workspace").

secdeva_test_failure("Test project", "no notification about several programmes") :-
    secdeva_test_mapProject(Project),
    not notification(Project, "Governance programme", "Several governance programmes", _).

secdeva_test_failure("Mapping test: project with the programme in this workspace", "no policy failure") :-
    secdeva_test_hereProject(Project),
    not policyCheckFailure(Project, "Governance programme", "Governance programme not found", _, _).

secdeva_test_failure("Mapping test: project with a programme in another workspace", "unexpected notification") :-
    secdeva_test_externalProject(Project),
    notification(Project, "Governance programme", _, _).

% A project inside the project with a programme in another workspace has an
% empty field. It has the setting of the project above it, so its compliance
% requirement H is external as a whole, and not missing.

secdeva_test_innerH(Card) :-
    field(Card, "title", "Mapping test: compliance requirement H in the inner project"),
    base_projectCardType(Card, "ismsa/cardTypes/assessedComplianceRequirement").

secdeva_test_failure("Inner requirement H", "fixture missing") :-
    not secdeva_test_innerH(_).

secdeva_test_failure("Inner requirement H", "assessment is not open") :-
    secdeva_test_innerH(Card),
    not field(Card, "base/fieldTypes/assessment", "open").

secdeva_test_failure("Inner requirement H", "not external as a whole") :-
    secdeva_test_innerH(Card),
    not ismsa_assessedRequirementWhollyExternal(Card).

secdeva_test_failure("Inner requirement H", "a mapped implementation is reported missing") :-
    secdeva_test_innerH(Card),
    ismsa_missingImplementation(Card, _).

% A legacy project (secdeva/cardTypes/project) inside the project with a
% programme in another workspace is linked to the second programme. A card in
% it has two closest projects: the legacy project and the outer project. The
% programme of the link wins, so requirement H in it is not external, and the
% shared activity that the second programme does not have is missing.

secdeva_test_legacyH(Card) :-
    field(Card, "title", "Mapping test: compliance requirement H in the legacy project"),
    base_projectCardType(Card, "ismsa/cardTypes/assessedComplianceRequirement").

secdeva_test_failure("Legacy requirement H", "fixture missing") :-
    not secdeva_test_legacyH(_).

secdeva_test_failure("Legacy requirement H", "fixture does not have two closest projects") :-
    secdeva_test_legacyH(Card),
    not 2 = #count { Project : secdeva_closestProject(Card, Project) }.

secdeva_test_failure("Legacy requirement H", "programme is not the second programme") :-
    secdeva_test_legacyH(Card),
    not ismsa_programmeOf(Card, Home) : field(Home, "title", "Testing - a second governance programme").

secdeva_test_failure("Legacy requirement H", "has an external implementation") :-
    secdeva_test_legacyH(Card),
    ismsa_externalImplementation(Card, _).

secdeva_test_failure("Legacy requirement H", "the shared activity is not missing") :-
    secdeva_test_legacyH(Card),
    not ismsa_missingImplementation(Card, "secdeva_test_map_central-control").

% Only the project that answers "In another workspace", the projects inside it,
% and the project inside a programme that answers so have a programme in
% another workspace. The legacy project has one too, but its link wins. The project inside the project that
% answers "In this workspace" does not.

secdeva_test_externalSetting("Mapping test: project with a programme in another workspace").
secdeva_test_externalSetting("Mapping test: project inside the project with a programme in another workspace").
secdeva_test_externalSetting("Mapping test: project inside a programme that says the programme is in another workspace").
secdeva_test_externalSetting("Mapping test: legacy project linked to the second programme, inside the project with a programme in another workspace").

secdeva_test_failure(Title, "programme in another workspace") :-
    ismsa_programmeExternalDeclared(Project),
    field(Project, "title", Title),
    not secdeva_test_externalSetting(Title).

secdeva_test_failure(Title, "no programme in another workspace") :-
    secdeva_test_externalSetting(Title),
    not ismsa_programmeExternalDeclared(Project) : field(Project, "title", Title).

secdeva_test_failure("Mapping test: project inside the project with the programme in this workspace", "fixture missing") :-
    not field(_, "title", "Mapping test: project inside the project with the programme in this workspace").

% A project that answers "In this workspace" gets the policy failure, and not the
% notification about several programmes.

secdeva_test_failure("Mapping test: project with the programme in this workspace", "notification about several programmes") :-
    secdeva_test_hereProject(Project),
    notification(Project, "Governance programme", "Several governance programmes", _).

% A project inside a programme that answers "In another workspace" keeps the
% programme of the tree, and a notification says so.

secdeva_test_inProgrammeElsewhere(Project) :-
    projectCard(Project),
    field(Project, "title", "Mapping test: project inside a programme that says the programme is in another workspace").

secdeva_test_failure("Project inside a programme, answer elsewhere", "fixture missing") :-
    not secdeva_test_inProgrammeElsewhere(_).

secdeva_test_failure("Project inside a programme, answer elsewhere", "no notification about the programme in this workspace") :-
    secdeva_test_inProgrammeElsewhere(Project),
    not notification(Project, "Governance programme", "Governance programme in this workspace", _).

secdeva_test_failure("Project inside a programme, answer elsewhere", "programme in another workspace applies") :-
    secdeva_test_inProgrammeElsewhere(Project),
    ismsa_programmeExternal(Project).

% The project inside a programme keeps the programme of the tree, and its
% compliance requirement is not external.

secdeva_test_failure("secdeva_test_map_compliance-g", "external in a project inside a programme") :-
    field(Requirement, "base/fieldTypes/identifier", "secdeva_test_map_compliance-g"),
    ismsa_externalImplementation(Requirement, _).

result((Subject, Reason)) :- secdeva_test_failure(Subject, Reason).

% remove: secdeva_e21home2
%
% A workspace with exactly one governance programme, "Testing - requirement
% mapping in a governance programme". The second programme of the test content
% is removed, with the project inside it.
%
% - A project at the root that is not inside another project is linked to the
%   programme automatically. This includes "Test project", the project that
%   answers "In this workspace", and the project that answers "In another
%   workspace".
% - A project inside another project gets no link of its own. It has the
%   programme through the project above it.
% - A project inside the programme gets no link.
% - The project that answers "In another workspace" uses the programme of this
%   workspace and gets a notification. Its requirements are not external.

secdeva_test_home(Home) :-
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome"),
    field(Home, "title", "Testing - requirement mapping in a governance programme").

secdeva_test_project(Title, Project) :-
    Title = ("Test project";
             "Mapping test: project with the programme in this workspace";
             "Mapping test: project with a programme in another workspace";
             "Mapping test: project inside the project with the programme in this workspace";
             "Mapping test: project in a governance programme"),
    projectCard(Project),
    field(Project, "title", Title).

secdeva_test_linked("Test project").
secdeva_test_linked("Mapping test: project with the programme in this workspace").
secdeva_test_linked("Mapping test: project with a programme in another workspace").

secdeva_test_failure("Programmes", "not exactly one programme") :-
    not 1 = #count { Home : base_projectCardType(Home, "ismsa/cardTypes/moduleHome") }.

secdeva_test_failure("Programme", "fixture missing") :-
    not secdeva_test_home(_).

secdeva_test_failure(Title, "fixture missing") :-
    Title = ("Test project";
             "Mapping test: project with the programme in this workspace";
             "Mapping test: project with a programme in another workspace";
             "Mapping test: project inside the project with the programme in this workspace";
             "Mapping test: project in a governance programme"),
    not secdeva_test_project(Title, _).

secdeva_test_failure(Title, "not linked to the programme") :-
    secdeva_test_linked(Title),
    secdeva_test_project(Title, Project),
    secdeva_test_home(Home),
    not link(Project, Home, "ismsa/linkTypes/governedBy").

secdeva_test_failure(Title, "linked to the programme") :-
    secdeva_test_project(Title, Project),
    not secdeva_test_linked(Title),
    link(Project, _, "ismsa/linkTypes/governedBy").

secdeva_test_failure(Title, "no programme") :-
    secdeva_test_project(Title, Project),
    secdeva_test_home(Home),
    not ismsa_programmeOf(Project, Home).

secdeva_test_failure(Title, "policy failure or notification about the programme") :-
    Title = ("Test project"; "Mapping test: project with the programme in this workspace"),
    secdeva_test_project(Title, Project),
    1 { policyCheckFailure(Project, "Governance programme", _, _, _); notification(Project, "Governance programme", _, _) }.

secdeva_test_failure("Mapping test: project with a programme in another workspace", "no notification about the programme in this workspace") :-
    secdeva_test_project("Mapping test: project with a programme in another workspace", Project),
    not notification(Project, "Governance programme", "Governance programme in this workspace", _).

% The shared activity of tests/requirement-mapping.lp

ismsa_organisationImplementation("secdeva_test_map_central-control").
secdeva_implements("secdeva_test_map_central-control", "secdeva_test_map_compliance-h", "").

secdeva_test_failure("Compliance requirement H", "fixture missing") :-
    not field(_, "base/fieldTypes/identifier", "secdeva_test_map_compliance-h").

secdeva_test_failure(Title, "external shared activity") :-
    ismsa_externalImplementation(Requirement, _),
    field(Requirement, "title", Title).

result((Subject, Reason)) :- secdeva_test_failure(Subject, Reason).

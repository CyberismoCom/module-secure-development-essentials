% remove: secdeva_d4inr8t6 secdeva_e21home2 secdeva_e21legac
%
% A workspace with no governance programme. The two programmes of the test
% content are removed, and so is the legacy project with a link to one of them. The project that answers "In this workspace" fails the
% policy check with the text for a workspace without a programme, and no
% project is linked to a programme.

secdeva_test_failure("Programmes", "the workspace still has a programme") :-
    base_projectCardType(_, "ismsa/cardTypes/moduleHome").

secdeva_test_hereProject(Project) :-
    projectCard(Project),
    field(Project, "title", "Mapping test: project with the programme in this workspace").

secdeva_test_failure("Mapping test: project with the programme in this workspace", "fixture missing") :-
    not secdeva_test_hereProject(_).

secdeva_test_failure("Mapping test: project with the programme in this workspace", "no policy failure for a workspace without a programme") :-
    secdeva_test_hereProject(Project),
    not policyCheckFailure(Project, "Governance programme", "Governance programme not found", "The field says that the governance programme is in this workspace, but the workspace has no governance programme. Create the governance programme, or change the field.", _).

secdeva_test_failure(Project, "linked to a programme") :-
    link(Project, _, "ismsa/linkTypes/governedBy").

secdeva_test_failure(Project, "notification about several programmes") :-
    notification(Project, "Governance programme", "Several governance programmes", _).

result((Subject, Reason)) :- secdeva_test_failure(Subject, Reason).

% SPDX-FileCopyrightText: Cyberismo Ltd and contributors
% SPDX-License-Identifier: AGPL-3.0-only

% The process diagram draws only the evidence that applies. In PE1 the planned
% document is archived, so the diagram shows the placeholder of the planned
% document and does not draw the archived document. The planned evidence is
% the same as in tests/planned-evidence.lp.
% model: secdeva/graphModels/processDiagram
% view: secdeva/graphViews/processTask
% params: {"cardKey": "@PE1 Planned document is archived"}

secdeva_evidence("secdeva_test_pe_control-1", "secdeva_test_pe_review", "Planned review").
secdeva_evidence("secdeva_test_pe_control-1", "secdeva_test_pe_document", "Planned document").

testCase("the archived document is not drawn").
testPass("the archived document is not drawn") :- k("PE1 Archived document", D), not node(D, _).
testCase("the review is drawn").
testPass("the review is drawn") :- k("PE1 Review", R), node(R, _).
testCase("the planned document has a placeholder").
testPass("the planned document has a placeholder") :-
    testModel(C), evidencePlaceholder(@concatenate(C, "secdeva_test_pe_document", "Planned document")).
testCase("the planned review has no placeholder").
testPass("the planned review has no placeholder") :-
    testModel(C), not evidencePlaceholder(@concatenate(C, "secdeva_test_pe_review", "Planned review")).

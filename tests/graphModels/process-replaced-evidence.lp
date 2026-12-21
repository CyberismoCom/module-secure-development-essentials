% SPDX-FileCopyrightText: Cyberismo Ltd and contributors
% SPDX-License-Identifier: AGPL-3.0-only

% In PE2 the planned document has an approved version and an archived
% version. The diagram draws the approved document, does not draw the
% archived one, and shows no placeholder. The planned evidence is the same
% as in tests/planned-evidence.lp.
% model: secdeva/graphModels/processDiagram
% view: secdeva/graphViews/processTask
% params: {"cardKey": "@PE2 Planned document is approved and an old one is archived"}

secdeva_evidence("secdeva_test_pe_control-2", "secdeva_test_pe_review", "Planned review").
secdeva_evidence("secdeva_test_pe_control-2", "secdeva_test_pe_document", "Planned document").

testCase("the approved document is drawn").
testPass("the approved document is drawn") :- k("PE2 Approved document", D), node(D, _).
testCase("the archived document is not drawn").
testPass("the archived document is not drawn") :- k("PE2 Archived document", D), not node(D, _).
testCase("no placeholder").
testPass("no placeholder") :- not evidencePlaceholder(_).

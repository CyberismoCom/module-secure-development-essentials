% SPDX-FileCopyrightText: Cyberismo Ltd and contributors
% SPDX-License-Identifier: AGPL-3.0-only

% The asset diagram shows an assessed security requirement that mitigates the
% risk, as it shows a requirement of the deprecated type.
% model: secdeva/graphModels/assetsRisksControls
% view: ismsa/graphViews/asset
% params: {"cardKey": "@Baseline requirements test: asset that presents the risk"}

testCase("the risk is drawn").
testPass("the risk is drawn") :- secdeva_test_card("Baseline requirements test: risk", R), node(R, _).
testCase("the assessed requirement is drawn").
testPass("the assessed requirement is drawn") :- secdeva_test_card("Baseline requirements test: assessed requirement below the risk", Q), node(Q, _).
testCase("the assessed requirement has a label").
testPass("the assessed requirement has a label") :-
    secdeva_test_card("Baseline requirements test: assessed requirement below the risk", Q), attr(node, Q, label, _).

% The cards are siblings of the asset, so the helper k does not find them.
secdeva_test_card(Title, Key) :- field(Key, "title", Title).

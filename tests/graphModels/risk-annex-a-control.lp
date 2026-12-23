% SPDX-FileCopyrightText: Cyberismo Ltd and contributors
% SPDX-License-Identifier: AGPL-3.0-only

% A risk with an Annex A control of the ISMS pro module (ismsb/cardTypes/annexAControl) that treats
% it. The control is not in this project, so the test adds it as facts. The view of ISMS essentials
% makes the control visible since version 1.18.0. The test does the same, so that it also passes with
% an earlier version.
% model: secdeva/graphModels/assetsRisksControls
% view: ismsa/graphViews/risk
% params: {"cardKey": "@ARL6 High risk outside a development project"}

field(secdeva_tstannexa, "cardType", "ismsb/cardTypes/annexAControl").
field(secdeva_tstannexa, "title", "Test control").
link(secdeva_tstannexa, Risk, "ismsa/linkTypes/mitigates") :- testModel(Risk).
visible(secdeva_tstannexa).

testCase("the risk is drawn").
testPass("the risk is drawn") :- testModel(Risk), node(Risk, toplevelGraph).
testCase("the Annex A control is drawn").
testPass("the Annex A control is drawn") :- node(secdeva_tstannexa, toplevelGraph).
testCase("the Annex A control has the label of a control").
testPass("the Annex A control has the label of a control") :-
    attr(node, secdeva_tstannexa, label, @concatenate("<<font point-size='32'> <b>", @wrap("Test control"), "</b> </font> <br/><font point-size='19'>Control</font>>")).
testCase("the control is linked to the risk").
testPass("the control is linked to the risk") :- testModel(Risk), edge((Risk, secdeva_tstannexa, 1), toplevelGraph).

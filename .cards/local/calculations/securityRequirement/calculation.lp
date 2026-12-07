onTransitionExecuteTransition(Requirement, "Reopen", ReviewTask, "Reopen") :-
  base_projectCardType(Requirement, "secdeva/cardTypes/requirement"),
  parent(ReviewTask, Requirement),
  base_projectCardType(ReviewTask, "base/cardTypes/task").

link(Requirement, Asset, "secdeva/linkTypes/appliesTo") :-
  base_projectCardType(Requirement, "secdeva/cardTypes/requirement"),
  link(Asset, Risk, "ismsa/linkTypes/presentsRisk"),
  link(Requirement, Risk, "ismsa/linkTypes/mitigates").

link(Requirement, Risk, "ismsa/linkTypes/mitigates") :-
  base_projectCardType(Risk, "ismsa/cardTypes/risk"),
  base_projectCardType(Requirement, "secdeva/cardTypes/requirement"),
  parent(Requirement, Risk).

% A rejected requirement is closed, but it was not done. Other rules, for
% example the assessed security requirements and the assessed compliance
% requirements of ismsa, then do not count it as done work or as a complete
% verification.
closedNotApplicable(Requirement) :-
  base_projectCardType(Requirement, "secdeva/cardTypes/requirement"),
  field(Requirement, "workflowState", "Closed as rejected").

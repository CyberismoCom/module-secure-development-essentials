selectAll.

% The development projects that need an update
% (secdeva/calculations/projectUpdate)

result(Project) :- secdeva_projectNeedsUpdate(Project).

childResult(Project, Register, "registersToMove") :-
  result(Project),
  secdeva_phaseRegisterToMove(Project, Register, _).
childObject(Register, Phase, "phase") :-
  secdeva_phaseRegisterToMove(_, Register, Phase).

childResult(Project, Card, "titlesToUpdate") :-
  result(Project),
  secdeva_titleToUpdate(Project, Card, _).
resultField(Card, "newTitle", Title, "shortText") :-
  secdeva_titleToUpdate(_, Card, Title).

childResult(Project, (Card, Field), "fieldsToSet") :-
  result(Project),
  secdeva_fieldToSet(Project, Card, Field, _).
resultField((Card, Field), "card", Card, "shortText") :-
  secdeva_fieldToSet(_, Card, Field, _).
resultField((Card, Field), "field", Field, "shortText") :-
  secdeva_fieldToSet(_, Card, Field, _).
resultField((Card, Field), "value", Value, "shortText") :-
  secdeva_fieldToSet(_, Card, Field, Value).

resultField(Project, "projectCardOutdated", "true", "shortText") :-
  result(Project),
  secdeva_projectCardOutdated(Project).

childResult(Project, Card, "removedTemplateCards") :-
  result(Project),
  secdeva_removedTemplateCard(Project, Card).

childResult(Project, Register, "oldCardTypes") :-
  result(Project),
  secdeva_registerWithOldCardType(Project, Register, _).
resultField(Register, "currentCardType", CardType, "shortText") :-
  secdeva_registerWithOldCardType(_, Register, CardType).

childResult(Project, Page, "earlierDescription") :-
  result(Project),
  secdeva_earlierDescriptionPage(Project, Page).

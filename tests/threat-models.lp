%* Assertion tests for more than one threat model in a project

Run from the project root:

    cyberismo calc run tests/threat-models.lp

The tests pass when "results" is empty. Each result is one failed assertion.

The fixtures are the three threat models under "Layered test project" >
"Design":
- secdeva_8jhxubhd "Threat model - Layered test project", the OT model with
  the risk "TMS1 Risk of the historian in the layered threat model",
- secdeva_i9b6gtui "Threat model - Grouped test project", the web model,
- secdeva_q0gpqv44 "Threat model - Layered test project", an empty model with
  the same title as the first one,
- secdeva_tobdkenb "Threat model - Layered test project", an archived model
  with the same title.
The project card "Layered test project" has the risk "TMS2 Risk of the whole
layered test project". Three models have the same title, so the tests find
the models by card key.

The tests cover secdeva/calculations/threatModel:
- secdeva_threatModelAsset: the assets of a threat model are its own
  elements, and not the elements of another threat model in the project,
- secdeva_threatModelRisk: the risks of a threat model are the risks of its
  own elements and the risks of its project,
- the notification about two threat models with the same title, which leaves
  out archived threat models,
- the assessment of an archived threat model.
*%

secdeva_test_model("layered", secdeva_8jhxubhd).
secdeva_test_model("grouped", secdeva_i9b6gtui).
secdeva_test_model("duplicate", secdeva_q0gpqv44).
secdeva_test_model("archived", secdeva_tobdkenb).

secdeva_test_card(Title, Card) :-
    field(Card, "title", Title),
    projectCard(Card).

secdeva_test_failure(Name, "fixture not found") :-
    secdeva_test_model(Name, Model),
    not base_projectCardType(Model, "secdeva/cardTypes/threatModel").

% secdeva_test_expectAsset(Model, Element, Expected): Expected says whether
% Element is an asset of the threat model Model.

secdeva_test_expectAsset("layered", "Remote access gateway", "yes").
secdeva_test_expectAsset("layered", "Process history", "yes").
secdeva_test_expectAsset("layered", "Remote Desktop", "yes").
secdeva_test_expectAsset("layered", "Control network", "yes").
secdeva_test_expectAsset("layered", "Web app", "no").
secdeva_test_expectAsset("layered", "Database", "no").
secdeva_test_expectAsset("layered", "Off-site parties", "no").
secdeva_test_expectAsset("layered", "Layered test project", "no").
secdeva_test_expectAsset("grouped", "Web app", "yes").
secdeva_test_expectAsset("grouped", "Database", "yes").
secdeva_test_expectAsset("grouped", "Remote access gateway", "no").
secdeva_test_expectAsset("grouped", "Process history", "no").
secdeva_test_expectAsset("duplicate", "Remote access gateway", "no").
secdeva_test_expectAsset("duplicate", "Web app", "no").

secdeva_test_failure((Name, Element), "fixture element not found") :-
    secdeva_test_expectAsset(Name, Element, _),
    not secdeva_test_card(Element, _).

secdeva_test_failure((Name, Element), "the element is not an asset of the threat model") :-
    secdeva_test_expectAsset(Name, Element, "yes"),
    secdeva_test_model(Name, Model),
    secdeva_test_card(Element, Card),
    not secdeva_threatModelAsset(Model, Card).

secdeva_test_failure((Name, Element), "the element of another threat model is an asset of this threat model") :-
    secdeva_test_expectAsset(Name, Element, "no"),
    secdeva_test_model(Name, Model),
    secdeva_test_card(Element, Card),
    secdeva_threatModelAsset(Model, Card).

% The risk of the historian belongs only to the layered model.

secdeva_test_risk("TMS1 Risk of the historian in the layered threat model").

secdeva_test_failure(Risk, "fixture risk not found") :-
    secdeva_test_risk(Risk),
    not secdeva_test_card(Risk, _).

secdeva_test_failure(("layered", Risk), "the risk is not a risk of the threat model") :-
    secdeva_test_risk(Risk),
    secdeva_test_card(Risk, Card),
    secdeva_test_model("layered", Model),
    not secdeva_threatModelRisk(Model, Card).

secdeva_test_failure((Name, Risk), "the risk of another threat model is a risk of this threat model") :-
    secdeva_test_risk(Risk),
    secdeva_test_card(Risk, Card),
    secdeva_test_model(Name, Model),
    Name != "layered",
    secdeva_threatModelRisk(Model, Card).

% The risk of the project belongs to all threat models of the project.

secdeva_test_projectRisk("TMS2 Risk of the whole layered test project").

secdeva_test_failure(Risk, "fixture risk not found") :-
    secdeva_test_projectRisk(Risk),
    not secdeva_test_card(Risk, _).

secdeva_test_failure((Name, Risk), "the risk of the project is not a risk of the threat model") :-
    secdeva_test_projectRisk(Risk),
    secdeva_test_card(Risk, Card),
    secdeva_test_model(Name, Model),
    not secdeva_threatModelRisk(Model, Card).

% The notification about the same title is on the two models that share the
% title, and not on the grouped model.

secdeva_test_sameTitleNotification(Model) :-
    notification(Model, "Threat model control", "Another threat model has the same title", _).

secdeva_test_failure("layered", "no notification about the same title") :-
    secdeva_test_model("layered", Model),
    not secdeva_test_sameTitleNotification(Model).

secdeva_test_failure("duplicate", "no notification about the same title") :-
    secdeva_test_model("duplicate", Model),
    not secdeva_test_sameTitleNotification(Model).

secdeva_test_failure("grouped", "a notification about the same title, but the title is unique") :-
    secdeva_test_model("grouped", Model),
    secdeva_test_sameTitleNotification(Model).

secdeva_test_failure("archived", "a notification about the same title on an archived threat model") :-
    secdeva_test_model("archived", Model),
    secdeva_test_sameTitleNotification(Model).

% An archived threat model is not applicable, like an archived document.

secdeva_test_failure("archived", "the assessment is not notApplicable") :-
    secdeva_test_model("archived", Model),
    not field(Model, "base/fieldTypes/assessment", "notApplicable").

% Results

result((Subject, Reason)) :- secdeva_test_failure(Subject, Reason).

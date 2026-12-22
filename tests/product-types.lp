%* Assertion tests for the product types of a project
(secdeva/calculations/productTypes and the field secdeva/fieldTypes/productTypes)

Run from the project root:

    cyberismo calc run tests/product-types.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are three projects under "Test content". Their titles start with
"Testing - product types". tests/reportCases has the tests of the texts.
*%

% The expected product types. The script that writes the text of the
% baseline requirements also writes these facts: secdeva_test_productType(Type).
% BEGIN GENERATED FACTS
secdeva_test_productType("device").
secdeva_test_productType("cloudService").
secdeva_test_productType("mobileApp").
secdeva_test_productType("desktopApp").
secdeva_test_productType("otSolution").
% END GENERATED FACTS

% Each product type of the test is a value of the field, and the other way round
secdeva_test_failure(Type, "the calculation does not know the product type") :-
    secdeva_test_productType(Type),
    not secdeva_productType(Type, _).

secdeva_test_failure(Type, "the calculation has a product type that the test does not expect") :-
    secdeva_productType(Type, _),
    not secdeva_test_productType(Type).

secdeva_test_failure(Type, "not a value of the field Product types") :-
    secdeva_productType(Type, _),
    not field(("secdeva/fieldTypes/productTypes", Type), "enumDisplayValue", _).

secdeva_test_failure(Type, "a value of the field Product types that the calculation does not know") :-
    field(("secdeva/fieldTypes/productTypes", Type), "enumDisplayValue", _),
    not secdeva_productType(Type, _).

secdeva_test_failure(Type, "the display name differs from the field Product types") :-
    secdeva_productType(Type, Name),
    field(("secdeva/fieldTypes/productTypes", Type), "enumDisplayValue", Display),
    Name != Display.

%
% The fixture projects
%

secdeva_test_project(Name, Project) :-
    secdeva_test_fixture(Name, Title),
    field(Project, "title", Title),
    base_projectCardType(Project, "secdeva/cardTypes/project2").

secdeva_test_fixture("selected", "Testing - product types: device and mobile app").
secdeva_test_fixture("nothing", "Testing - product types: nothing selected").
% A project with a product type, but without the baseline requirements. Its register has
% no notification.
secdeva_test_fixture("types only", "Testing - product types: product type without the baseline requirements").
% A project without the baseline requirements and without product types
secdeva_test_fixture("no baseline requirements", "Testing - requirement review setting").

secdeva_test_failure(Name, "fixture project missing") :-
    secdeva_test_fixture(Name, _),
    not secdeva_test_project(Name, _).

% secdeva_test_expectType(Fixture, Type): a product type of the project
secdeva_test_expectType("selected", "device").
secdeva_test_expectType("selected", "mobileApp").
secdeva_test_expectType("types only", "device").

secdeva_test_failure(Name, @concatenate("product type missing: ", Type)) :-
    secdeva_test_expectType(Name, Type),
    secdeva_test_project(Name, Project),
    not secdeva_projectProductType(Project, Type).

secdeva_test_failure(Name, @concatenate("unexpected product type: ", Type)) :-
    secdeva_test_project(Name, Project),
    secdeva_projectProductType(Project, Type),
    not secdeva_test_expectType(Name, Type).

% The baseline requirements
secdeva_test_expectBaselineRequirements("selected").
secdeva_test_expectBaselineRequirements("nothing").

secdeva_test_failure(Name, "the project should have the baseline requirements") :-
    secdeva_test_expectBaselineRequirements(Name),
    secdeva_test_project(Name, Project),
    not secdeva_projectHasBaselineRequirements(Project).

secdeva_test_failure(Name, "the project should not have the baseline requirements") :-
    secdeva_test_project(Name, Project),
    secdeva_projectHasBaselineRequirements(Project),
    not secdeva_test_expectBaselineRequirements(Name).

% The notification. Only the register of the project with the baseline requirements and
% without a product type has it.
secdeva_test_notified(Name) :-
    secdeva_test_project(Name, Project),
    secdeva_productTypeRegister(Project, Register),
    notification(Register, "Security requirements", "Product types not selected", _).

secdeva_test_failure("nothing", "notification missing: Product types not selected") :-
    not secdeva_test_notified("nothing").

secdeva_test_failure(Name, "unexpected notification: Product types not selected") :-
    secdeva_test_notified(Name),
    Name != "nothing".

% Only a security requirement register has the notification
secdeva_test_failure(Card, "the notification is on a card that is not a security requirement register") :-
    notification(Card, _, "Product types not selected", _),
    not base_projectCardType(Card, "secdeva/cardTypes/securityRequirementRegister").

result((Subject, Reason)) :- secdeva_test_failure(Subject, Reason).

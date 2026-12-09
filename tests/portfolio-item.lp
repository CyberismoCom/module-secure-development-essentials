%
% Tests for the portfolio item (secdeva/calculations/portfolioItem)
%
% Run with: cyberismo calc run tests/portfolio-item.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% The test items are under "Test content", with titles that start with "Portfolio test". They
% are matched by identifier, never by card key.
%
% secdeva_pfExpect(Identifier, Role, Scope, Failure): Role is the supply chain role, or "-" when
% no role is derived. Scope is the calculated CRA scope. Failure is the title of the only
% policy check failure that the item has, or "-" when it has none.
%

secdeva_pfExpect("secdeva_test_pf_new", "-", "toAnalyse", "Delivery model is a required field").
secdeva_pfExpect("secdeva_test_pf_own-in-scope", "manufacturer", "inScope", "-").
secdeva_pfExpect("secdeva_test_pf_own-no-category", "manufacturer", "inScope", "CRA product category not given").
secdeva_pfExpect("secdeva_test_pf_imported", "importer", "inScope", "-").
secdeva_pfExpect("secdeva_test_pf_operated", "none", "outOfScope", "-").
secdeva_pfExpect("secdeva_test_pf_not-digital", "manufacturer", "outOfScope", "Justification not given for a product out of the CRA scope").
secdeva_pfExpect("secdeva_test_pf_partial", "manufacturer", "toAnalyse", "The CRA scope is not analysed").
secdeva_pfExpect("secdeva_test_pf_family-no-count", "distributor", "inScope", "Number of products not given").
secdeva_pfExpect("secdeva_test_pf_no-support-period", "manufacturer", "inScope", "Support period status not given").

% The expected explanations of the scope, where the case decides which one shows

secdeva_pfExpectExplanation("secdeva_test_pf_operated", "We do not place the product on the market, so we have no supply chain role for it.").
secdeva_pfExpectExplanation("secdeva_test_pf_not-digital", "The product is not a product with digital elements.").
secdeva_pfExpectExplanation("secdeva_test_pf_imported", "The CRA applies, and we are the importer of the product.").

secdeva_pfCard(Id, Card) :-
    secdeva_pfExpect(Id, _, _, _),
    field(Card, "base/fieldTypes/identifier", Id).

result(("FAIL test item not found", Id)) :-
    secdeva_pfExpect(Id, _, _, _),
    not secdeva_pfCard(Id, _).

result(("FAIL test item is not a portfolio item", Id)) :-
    secdeva_pfCard(Id, Card),
    not base_projectCardType(Card, "secdeva/cardTypes/portfolioItem").

% The role

result(("FAIL wrong supply chain role", Id, Role)) :-
    secdeva_pfCard(Id, Card),
    secdeva_pfExpect(Id, Expected, _, _),
    fieldCalculated(Card, "secdeva/fieldTypes/supplyChainRole", Role),
    Role != Expected.

result(("FAIL supply chain role missing", Id, Expected)) :-
    secdeva_pfCard(Id, Card),
    secdeva_pfExpect(Id, Expected, _, _),
    Expected != "-",
    not fieldCalculated(Card, "secdeva/fieldTypes/supplyChainRole", Expected).

% The scope: exactly one value, and the expected one

result(("FAIL wrong CRA scope", Id, Scope)) :-
    secdeva_pfCard(Id, Card),
    secdeva_pfExpect(Id, _, Expected, _),
    fieldCalculated(Card, "secdeva/fieldTypes/craScope", Scope),
    Scope != Expected.

result(("FAIL CRA scope missing", Id)) :-
    secdeva_pfCard(Id, Card),
    secdeva_pfExpect(Id, _, Expected, _),
    not fieldCalculated(Card, "secdeva/fieldTypes/craScope", Expected).

result(("FAIL not exactly one CRA scope explanation", Id, N)) :-
    secdeva_pfCard(Id, Card),
    N = #count { E : fieldCalculated(Card, "secdeva/fieldTypes/craScopeExplanation", E) },
    N != 1.

result(("FAIL wrong CRA scope explanation", Id)) :-
    secdeva_pfCard(Id, Card),
    secdeva_pfExpectExplanation(Id, Expected),
    not fieldCalculated(Card, "secdeva/fieldTypes/craScopeExplanation", Expected).

% The policy checks: the expected failure and no other

result(("FAIL expected policy check failure missing", Id, Title)) :-
    secdeva_pfCard(Id, Card),
    secdeva_pfExpect(Id, _, _, Title),
    Title != "-",
    not policyCheckFailure(Card, "Product portfolio", Title, _, _).

result(("FAIL unexpected policy check failure", Id, Title)) :-
    secdeva_pfCard(Id, Card),
    secdeva_pfExpect(Id, _, _, Expected),
    policyCheckFailure(Card, _, Title, _, _),
    Title != Expected.

result(("FAIL unexpected policy check failure", Id, Title)) :-
    secdeva_pfCard(Id, Card),
    secdeva_pfExpect(Id, _, _, Expected),
    policyCheckFailure(Card, _, Title, _),
    Title != Expected.

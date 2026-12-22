%
% Tests for the portfolio item (secdeva/calculations/portfolioItem)
%
% Run with: cyberismo calc run tests/portfolio-item.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% The test items are under "Test content", with titles that start with "Portfolio test". They
% are matched by identifier, never by card key.
%
% secdeva_pfExpect(Identifier, Role, Scope): Role is the supply chain role, or "-" when no role
% is derived. Scope is the calculated CRA scope.
% secdeva_pfExpectFailure(Identifier, Title): a policy check failure that the item has. An item
% has exactly the failures listed for it.
%
% The imported item and the item without a number of products (a distributor) have no product
% category and no support period status. Only a manufacturer must give them.
%

secdeva_pfExpect("secdeva_test_pf_new", "-", "toAnalyse").
secdeva_pfExpect("secdeva_test_pf_own-in-scope", "manufacturer", "inScope").
secdeva_pfExpect("secdeva_test_pf_own-no-category", "manufacturer", "inScope").
secdeva_pfExpect("secdeva_test_pf_imported", "importer", "inScope").
secdeva_pfExpect("secdeva_test_pf_operated", "none", "outOfScope").
secdeva_pfExpect("secdeva_test_pf_not-digital", "manufacturer", "outOfScope").
secdeva_pfExpect("secdeva_test_pf_partial", "manufacturer", "toAnalyse").
secdeva_pfExpect("secdeva_test_pf_no-count", "distributor", "inScope").
secdeva_pfExpect("secdeva_test_pf_no-support-period", "manufacturer", "inScope").
secdeva_pfExpect("secdeva_test_pf_own-delivered", "manufacturer", "inScope").
secdeva_pfExpect("secdeva_test_pf_no-origin", "-", "toAnalyse").
secdeva_pfExpect("secdeva_test_pf_third-party-developed", "-", "toAnalyse").
secdeva_pfExpect("secdeva_test_pf_retired-no-date", "manufacturer", "toAnalyse").
secdeva_pfExpect("secdeva_test_pf_retired-before-2027", "manufacturer", "reportingOnly").
secdeva_pfExpect("secdeva_test_pf_retired-after-2027", "manufacturer", "inScope").
secdeva_pfExpect("secdeva_test_pf_retired-no-eu", "manufacturer", "outOfScope").
secdeva_pfExpect("secdeva_test_pf_active-before-2027", "manufacturer", "reportingOnly").
secdeva_pfExpect("secdeva_test_pf_imported-before-2027", "importer", "outOfScope").
secdeva_pfExpect("secdeva_test_pf_no-remote-data", "manufacturer", "inScope").
secdeva_pfExpect("secdeva_test_pf_zero-count", "manufacturer", "inScope").
secdeva_pfExpect("secdeva_test_pf_no-eu-answer", "manufacturer", "toAnalyse").
secdeva_pfExpect("secdeva_test_pf_one-answer", "manufacturer", "outOfScope").
secdeva_pfExpect("secdeva_test_pf_excluded", "manufacturer", "outOfScope").
secdeva_pfExpect("secdeva_test_pf_integrated", "integratedComponent", "outOfScope").
secdeva_pfExpect("secdeva_test_pf_no-digital-answer", "manufacturer", "toAnalyse").
secdeva_pfExpect("secdeva_test_pf_no-exclusion-answer", "manufacturer", "toAnalyse").

secdeva_pfExpectFailure("secdeva_test_pf_new", "Origin is a required field").
secdeva_pfExpectFailure("secdeva_test_pf_new", "Delivery model is a required field").
secdeva_pfExpectFailure("secdeva_test_pf_own-no-category", "CRA product category not given").
secdeva_pfExpectFailure("secdeva_test_pf_not-digital", "Justification not given for a product out of the CRA scope").
secdeva_pfExpectFailure("secdeva_test_pf_partial", "The CRA scope is not analysed").
secdeva_pfExpectFailure("secdeva_test_pf_no-count", "Number of products not given").
secdeva_pfExpectFailure("secdeva_test_pf_no-support-period", "Support period status not given").
secdeva_pfExpectFailure("secdeva_test_pf_no-origin", "Origin is a required field").
secdeva_pfExpectFailure("secdeva_test_pf_third-party-developed", "Only an own product can be developed by us").
secdeva_pfExpectFailure("secdeva_test_pf_retired-no-date", "Question about 11 December 2027 not answered for a retired product").
secdeva_pfExpectFailure("secdeva_test_pf_active-before-2027", "Remote data processing not given").
secdeva_pfExpectFailure("secdeva_test_pf_no-remote-data", "Remote data processing not given").
secdeva_pfExpectFailure("secdeva_test_pf_zero-count", "Number of products is less than 1").
secdeva_pfExpectFailure("secdeva_test_pf_no-eu-answer", "The CRA scope is not analysed").
secdeva_pfExpectFailure("secdeva_test_pf_no-digital-answer", "The CRA scope is not analysed").
secdeva_pfExpectFailure("secdeva_test_pf_no-exclusion-answer", "The CRA scope is not analysed").

% The fields that the failure "The CRA scope is not analysed" points to: the open questions only

secdeva_pfExpectOpenQuestion("secdeva_test_pf_partial", "secdeva/fieldTypes/craExclusion").
secdeva_pfExpectOpenQuestion("secdeva_test_pf_partial", "secdeva/fieldTypes/craEuMarket").
secdeva_pfExpectOpenQuestion("secdeva_test_pf_no-eu-answer", "secdeva/fieldTypes/craEuMarket").
secdeva_pfExpectOpenQuestion("secdeva_test_pf_no-digital-answer", "secdeva/fieldTypes/craProductWithDigitalElements").
secdeva_pfExpectOpenQuestion("secdeva_test_pf_no-exclusion-answer", "secdeva/fieldTypes/craExclusion").

% The expected explanations of the scope, where the case decides which one shows

secdeva_pfExpectExplanation("secdeva_test_pf_operated", "We do not place the product on the market, so we have no supply chain role for it.").
secdeva_pfExpectExplanation("secdeva_test_pf_not-digital", "The product is not a product with digital elements.").
secdeva_pfExpectExplanation("secdeva_test_pf_excluded", "Article 2 of the CRA excludes the product.").
secdeva_pfExpectExplanation("secdeva_test_pf_integrated", "The product is a built-in component of another product, so the obligations come with that product.").
secdeva_pfExpectExplanation("secdeva_test_pf_third-party-developed", "Some answers are missing or contradict each other. The policy checks show what to correct.").
secdeva_pfExpectExplanation("secdeva_test_pf_imported", "The CRA applies, and we are the importer of the product.").
secdeva_pfExpectExplanation("secdeva_test_pf_retired-no-date", "The product is retired. Record whether units were placed on the EU market on or after 11 December 2027.").
secdeva_pfExpectExplanation("secdeva_test_pf_retired-before-2027", "All units were placed on the market before 11 December 2027, so only the reporting obligations of the manufacturer apply.").
secdeva_pfExpectExplanation("secdeva_test_pf_retired-after-2027", "The CRA applies, and we are the manufacturer of the product.").
secdeva_pfExpectExplanation("secdeva_test_pf_imported-before-2027", "All units were placed on the market before 11 December 2027, so only the reporting obligations apply, and they belong to the manufacturer.").

secdeva_pfCard(Id, Card) :-
    secdeva_pfExpect(Id, _, _),
    field(Card, "base/fieldTypes/identifier", Id).

result(("FAIL test item not found", Id)) :-
    secdeva_pfExpect(Id, _, _),
    not secdeva_pfCard(Id, _).

result(("FAIL test item is not a portfolio item", Id)) :-
    secdeva_pfCard(Id, Card),
    not base_projectCardType(Card, "secdeva/cardTypes/portfolioItem").

% The role: derived, or set by hand

result(("FAIL wrong supply chain role", Id, Role)) :-
    secdeva_pfCard(Id, Card),
    secdeva_pfExpect(Id, Expected, _),
    field(Card, "secdeva/fieldTypes/supplyChainRole", Role),
    Role != Expected.

result(("FAIL supply chain role missing", Id, Expected)) :-
    secdeva_pfCard(Id, Card),
    secdeva_pfExpect(Id, Expected, _),
    Expected != "-",
    not field(Card, "secdeva/fieldTypes/supplyChainRole", Expected).

% The scope: exactly one value, and the expected one

result(("FAIL wrong CRA scope", Id, Scope)) :-
    secdeva_pfCard(Id, Card),
    secdeva_pfExpect(Id, _, Expected),
    fieldCalculated(Card, "secdeva/fieldTypes/craScope", Scope),
    Scope != Expected.

result(("FAIL CRA scope missing", Id)) :-
    secdeva_pfCard(Id, Card),
    secdeva_pfExpect(Id, _, Expected),
    not fieldCalculated(Card, "secdeva/fieldTypes/craScope", Expected).

result(("FAIL not exactly one CRA scope explanation", Id, N)) :-
    secdeva_pfCard(Id, Card),
    N = #count { E : fieldCalculated(Card, "secdeva/fieldTypes/craScopeExplanation", E) },
    N != 1.

result(("FAIL wrong CRA scope explanation", Id)) :-
    secdeva_pfCard(Id, Card),
    secdeva_pfExpectExplanation(Id, Expected),
    not fieldCalculated(Card, "secdeva/fieldTypes/craScopeExplanation", Expected).

% The policy checks: the expected failures and no other

result(("FAIL expected policy check failure missing", Id, Title)) :-
    secdeva_pfCard(Id, Card),
    secdeva_pfExpectFailure(Id, Title),
    not policyCheckFailure(Card, "Product portfolio", Title, _, _).

result(("FAIL unexpected policy check failure", Id, Title)) :-
    secdeva_pfCard(Id, Card),
    policyCheckFailure(Card, _, Title, _, _),
    not secdeva_pfExpectFailure(Id, Title).

result(("FAIL unexpected policy check failure", Id, Title)) :-
    secdeva_pfCard(Id, Card),
    policyCheckFailure(Card, _, Title, _),
    not secdeva_pfExpectFailure(Id, Title).

result(("FAIL open CRA question not reported on its field", Id, Field)) :-
    secdeva_pfCard(Id, Card),
    secdeva_pfExpectOpenQuestion(Id, Field),
    not policyCheckFailure(Card, "Product portfolio", "The CRA scope is not analysed", _, Field).

result(("FAIL answered CRA question reported as open", Id, Field)) :-
    secdeva_pfCard(Id, Card),
    policyCheckFailure(Card, "Product portfolio", "The CRA scope is not analysed", _, Field),
    not secdeva_pfExpectOpenQuestion(Id, Field).

% Products linked to a portfolio item (secdeva/linkTypes/inPortfolioItem)
%
% Two products of the solution structure tests link to "Portfolio test: own product in scope"
% (manufacturer). The own product has the same role, and the third-party product is a
% distributor, so only that product and the item get the notification.
%
% An inactive product (a distributor) links to "Portfolio test: imported product" (importer). The
% roles differ, but an inactive product gives no notification on either card.

secdeva_pfExpectRoleNotification("secdeva_test_ss_active_complete_third", "yes").
secdeva_pfExpectRoleNotification("secdeva_test_ss_umbrella", "no").
secdeva_pfExpectRoleNotification("secdeva_test_pf_own-in-scope", "yes").
secdeva_pfExpectRoleNotification("secdeva_test_pf_inactive-product", "no").
secdeva_pfExpectRoleNotification("secdeva_test_pf_imported", "no").

secdeva_pfRoleNotificationCard(Card) :-
    notification(Card, "Product portfolio", "Supply chain role different from the portfolio item", _).
secdeva_pfRoleNotificationCard(Card) :-
    notification(Card, "Product portfolio", "Supply chain role different from a product", _).

result(("FAIL role notification missing", Id)) :-
    secdeva_pfExpectRoleNotification(Id, "yes"),
    field(Card, "base/fieldTypes/identifier", Id),
    not secdeva_pfRoleNotificationCard(Card).

result(("FAIL unexpected role notification", Id)) :-
    secdeva_pfExpectRoleNotification(Id, "no"),
    field(Card, "base/fieldTypes/identifier", Id),
    secdeva_pfRoleNotificationCard(Card).

result(("FAIL test card not found", Id)) :-
    secdeva_pfExpectRoleNotification(Id, _),
    not field(_, "base/fieldTypes/identifier", Id).

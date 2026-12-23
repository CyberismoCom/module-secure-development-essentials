%* Assertion tests for the baseline security requirements
(secdeva/templates/baselineSecurityRequirements) and for the shared predicate
secdeva_securityRequirementCard (secdeva/calculations/securityRequirement)

Run from the project root:

    cyberismo calc run tests/baseline-security-requirements.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are under "Test content" > "Test project" > "Testing - baseline
security requirements". The test project does not have the baseline requirements.
*%

#const baselineRequirements = "secdeva/templates/baselineSecurityRequirements".

% The identifiers are permanent. A change here is a breaking change for every
% module that maps to the baseline requirements.
secdeva_test_baselineRequirement("secdeva_security-requirement_no-known-exploitable-vulnerabilities", "No known exploitable vulnerabilities").
secdeva_test_baselineRequirement("secdeva_security-requirement_secure-by-default", "Secure default configuration").
secdeva_test_baselineRequirement("secdeva_security-requirement_minimal-default-functionality", "Minimal functionality by default, with explicit opt-in").
secdeva_test_baselineRequirement("secdeva_security-requirement_secure-initial-access", "Secure initial access and mandatory security onboarding").
secdeva_test_baselineRequirement("secdeva_security-requirement_security-updates", "Automatic security updates").
secdeva_test_baselineRequirement("secdeva_security-requirement_authentic-and-safe-updates", "Authentic and safe updates").
secdeva_test_baselineRequirement("secdeva_security-requirement_identification-and-authentication", "Identification and authentication").
secdeva_test_baselineRequirement("secdeva_security-requirement_access-control", "Least-privilege access control").
secdeva_test_baselineRequirement("secdeva_security-requirement_unique-instance-identity-and-secrets", "Unique identity and secrets for each device or instance").
secdeva_test_baselineRequirement("secdeva_security-requirement_confidentiality-of-data", "Confidentiality of data at rest and in transit").
secdeva_test_baselineRequirement("secdeva_security-requirement_secure-communication", "Secure communication by default").
secdeva_test_baselineRequirement("secdeva_security-requirement_integrity-of-data", "Integrity of data, commands, software, and configuration").
secdeva_test_baselineRequirement("secdeva_security-requirement_data-minimisation", "Data minimisation").
secdeva_test_baselineRequirement("secdeva_security-requirement_availability-of-essential-functions", "Availability and resilience of essential functions").
secdeva_test_baselineRequirement("secdeva_security-requirement_minimise-negative-impact", "Limited negative impact on other devices and networks").
secdeva_test_baselineRequirement("secdeva_security-requirement_limit-attack-surfaces", "Limited attack surface").
secdeva_test_baselineRequirement("secdeva_security-requirement_reduce-the-impact-of-incidents", "Exploitation mitigation and containment").
secdeva_test_baselineRequirement("secdeva_security-requirement_monitoring", "Security event logging").
secdeva_test_baselineRequirement("secdeva_security-requirement_visible-security-status", "Visible security status and clear security messages").
secdeva_test_baselineRequirement("secdeva_security-requirement_secure-deletion-recovery-and-transfer", "Secure deletion, reset, recovery, and ownership transfer").
secdeva_test_baselineRequirement("secdeva_security-requirement_notification-about-end-of-support", "Notification about the end of support").
secdeva_test_baselineRequirement("secdeva_security-requirement_component-inventory", "Identification and component inventory").

% A card of the template
secdeva_test_templateCard(Card) :- parent(Card, baselineRequirements).

% Each baseline requirement is in the template once, with its title, as an assessed
% security requirement
secdeva_test_failure(Id, "not in the template") :-
    secdeva_test_baselineRequirement(Id, _),
    not field(Card, "base/fieldTypes/identifier", Id) : secdeva_test_templateCard(Card).

secdeva_test_failure(Id, "more than once in the template") :-
    secdeva_test_baselineRequirement(Id, _),
    #count { Card : secdeva_test_templateCard(Card), field(Card, "base/fieldTypes/identifier", Id) } > 1.

secdeva_test_failure(Id, @concatenate("title is not: ", Title)) :-
    secdeva_test_baselineRequirement(Id, Title),
    secdeva_test_templateCard(Card),
    field(Card, "base/fieldTypes/identifier", Id),
    not field(Card, "title", Title).

secdeva_test_failure(Card, "not an assessed security requirement") :-
    secdeva_test_templateCard(Card),
    not field(Card, "cardType", "ismsa/cardTypes/assessedSecurityRequirement").

secdeva_test_failure(Card, "not a baseline requirement") :-
    secdeva_test_templateCard(Card),
    field(Card, "base/fieldTypes/identifier", Id),
    not secdeva_test_baselineRequirement(Id, _).

secdeva_test_failure(Card, "no identifier") :-
    secdeva_test_templateCard(Card),
    not field(Card, "base/fieldTypes/identifier", _).

% The baseline requirements have their own ranks, so that they show in the order R01 to R22
secdeva_test_failure(Rank, "two baseline requirements have the same rank") :-
    secdeva_test_templateCard(Card1),
    secdeva_test_templateCard(Card2),
    Card1 < Card2,
    field(Card1, "rank", Rank),
    field(Card2, "rank", Rank).

% The security requirement register has a button that installs the template,
% and the button disappears when the first baseline requirement is below the register
secdeva_test_failure(baselineRequirements, "no install button on the security requirement register") :-
    not secdeva_installableExtension("secdeva_register_security-requirements", _, baselineRequirements, _, _).

secdeva_test_failure(Example, "the example identifier of the install button is not a baseline requirement") :-
    secdeva_installableExtension("secdeva_register_security-requirements", _, baselineRequirements, _, Example),
    not secdeva_test_baselineRequirement(Example, _).

% F2 with a real baseline requirement: a compliance requirement that a baseline requirement
% implements, in a project without the baseline requirements, names the baseline requirement by the
% title of its template card and stays "Not started"
secdeva_implements("secdeva_security-requirement_data-minimisation", "secdeva_test_baseline_compliance", "").

secdeva_test_failure("secdeva_test_baseline_compliance", "the missing baseline requirement is not named") :-
    field(Card, "base/fieldTypes/identifier", "secdeva_test_baseline_compliance"),
    secdeva_closestProject(Card, _),
    not field(Card, "base/fieldTypes/assessmentExplanation", "The requirement is needed, but the planned implementation \"Data minimisation\" is missing").

secdeva_test_failure("secdeva_test_baseline_compliance", "assessment is not notStarted") :-
    field(Card, "base/fieldTypes/identifier", "secdeva_test_baseline_compliance"),
    secdeva_closestProject(Card, _),
    not field(Card, "base/fieldTypes/assessment", "notStarted").

% secdeva_securityRequirementCard holds for both card types
secdeva_test_failure("secdeva_securityRequirementCard", "does not hold for an assessed security requirement") :-
    not secdeva_securityRequirementCard(Card) : secdeva_test_templateCard(Card).

secdeva_test_failure("secdeva_securityRequirementCard", "does not hold for a requirement of the deprecated type") :-
    #count { Card : field(Card, "cardType", "secdeva/cardTypes/requirement"), secdeva_securityRequirementCard(Card) } = 0.

% An assessed requirement below a risk mitigates the risk, and it applies to
% the asset that presents the risk, as a requirement of the deprecated type does
secdeva_test_fixture(Name, Card) :-
    field(Card, "title", Title),
    secdeva_closestProject(Card, _),
    Name = ("risk"; "requirement"; "asset"),
    secdeva_test_fixtureTitle(Name, Title).

secdeva_test_fixtureTitle("risk", "Baseline requirements test: risk").
secdeva_test_fixtureTitle("requirement", "Baseline requirements test: assessed requirement below the risk").
secdeva_test_fixtureTitle("asset", "Baseline requirements test: asset that presents the risk").

secdeva_test_failure(Name, "fixture missing") :-
    secdeva_test_fixtureTitle(Name, _),
    not secdeva_test_fixture(Name, _).

secdeva_test_failure("requirement -> risk", "mitigates link missing") :-
    secdeva_test_fixture("requirement", Requirement),
    secdeva_test_fixture("risk", Risk),
    not link(Requirement, Risk, "ismsa/linkTypes/mitigates").

secdeva_test_failure("requirement -> asset", "appliesTo link missing") :-
    secdeva_test_fixture("requirement", Requirement),
    secdeva_test_fixture("asset", Asset),
    not link(Requirement, Asset, "secdeva/linkTypes/appliesTo").

result((Subject, Reason)) :- secdeva_test_failure(Subject, Reason).

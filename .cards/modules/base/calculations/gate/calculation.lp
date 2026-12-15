% Gates for checks in CI/CD pipelines (base/reports/gateCheck).
%
% A gate is a card whose assessment (base/fieldTypes/assessment) is the
% verdict of a check, for example a release card. The module that owns the
% gate calculates its assessment. An explained override of the assessment is
% a waiver. Base calculates no verdict.
%
% base_gate(Gate, Type, Instance): the card Gate is a gate of the gate type
% Type, and CI names it Instance. A gate type has the form of the values of
% base/fieldTypes/identifier: the module prefix, the kind, and a kebab-case
% name, for example "secdeva_gate_release". The instance name is a string,
% for example the version "1.4.0". A gate with two instance names has two
% facts.
%
% base_gateType(Type, Name): the gate type Type has the display name Name,
% for example "Release check". The gate check report names its test suite
% with it. Without it, the report uses the gate type.
%
% base_gateScope(Gate, Card): the card Card is in the scope of Gate. The gate
% check report shows the assessment, the policy checks, and the notifications
% of each card in scope. Rules only add cards. Base gives no default scope.
%
% base_gateTarget(Gate, Card): the card Card is in the target of Gate: the
% gate works toward it, but it does not block the gate. The gate check lists
% the cards in the target that are not OK or Not needed, apart from the test
% cases: in Markdown, and in the system-out of the JUnit test suite. A card
% in the scope of the gate is not shown in its target.
%
% A rule for base_gateScope or base_gateTarget must not read assessments, policy checks, or
% notifications. The module calculates the gate assessment from the scope,
% so such a rule makes a loop through negation, and the program can have no
% answer.
#defined base_gate/3.
#defined base_gateType/2.
#defined base_gateScope/2.
#defined base_gateTarget/2.

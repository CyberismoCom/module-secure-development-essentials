%* Assertion tests for the development tools of secdeva

Run from the project root:

    cyberismo calc run tests/development-tools.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are under "Test content" > "Development tool tests", and in the
two test projects. The tests find them by title.

The tests cover secdeva/calculations/developmentTools:
- the document about the development tools and its tool cards: the required
  details, the rules that deny "Approve", the failure of an approved
  document that is not complete, the notification about tools that changed
  after the last review, and the lock of the tools of an approved or archived
  document,
- the facts that tell if a project has the control "Manage development tools"
  and if it manages its tools with it,
- the evidence link from the document to the control,
- the library part that adds the control.
*%

secdeva_test_card(Title, Card) :-
    field(Card, "title", Title),
    projectCard(Card).

% secdeva_test_expectTools(Title, Tools, Missing, Complete, ApprovedFailure):
% the number of tools that are not archived, the number of tools with missing
% details, whether the document is complete, and whether the document has the
% failure "Incomplete development tools in an approved document".

secdeva_test_expectTools("DT1 Development tools document without tools", 0, 0, "no", "no").
secdeva_test_expectTools("DT2 Development tools document with a tool without details", 1, 1, "no", "no").
secdeva_test_expectTools("DT3 Development tools document with a complete tool and an archived tool", 1, 0, "yes", "no").
secdeva_test_expectTools("DT4 Approved development tools document with a tool without details", 1, 1, "no", "yes").
secdeva_test_expectTools("DT5 Archived development tools document with a tool without details", 0, 0, "no", "no").

secdeva_test_failure(Title, "fixture not found") :-
    secdeva_test_expectTools(Title, _, _, _, _),
    not secdeva_test_card(Title, _).

secdeva_test_failure(Title, "not a development tools document") :-
    secdeva_test_expectTools(Title, _, _, _, _),
    secdeva_test_card(Title, Document),
    not secdeva_developmentToolsDocument(Document).

secdeva_test_failure(Title, "wrong number of tools") :-
    secdeva_test_expectTools(Title, Tools, _, _, _),
    secdeva_test_card(Title, Document),
    not secdeva_developmentToolCount(Document, Tools).

secdeva_test_failure(Title, "wrong number of tools with missing details") :-
    secdeva_test_expectTools(Title, _, Missing, _, _),
    secdeva_test_card(Title, Document),
    not secdeva_developmentToolDetailsMissingCount(Document, Missing).

secdeva_test_failure(Title, "document is not complete") :-
    secdeva_test_expectTools(Title, _, _, "yes", _),
    secdeva_test_card(Title, Document),
    not secdeva_developmentToolsComplete(Document).

secdeva_test_failure(Title, "document is complete") :-
    secdeva_test_expectTools(Title, _, _, "no", _),
    secdeva_test_card(Title, Document),
    secdeva_developmentToolsComplete(Document).

% Approve is denied exactly when the document is not complete.

secdeva_test_failure(Title, "Approve is not denied") :-
    secdeva_test_expectTools(Title, _, _, "no", _),
    secdeva_test_card(Title, Document),
    not transitionDenied(Document, "Approve", _).

secdeva_test_toolsApproveDenied(Document) :-
    transitionDenied(Document, "Approve", "Add at least one development tool before approving.").
secdeva_test_toolsApproveDenied(Document) :-
    transitionDenied(Document, "Approve", "Complete the development tools before approving: 1 tool(s) with missing details.").

secdeva_test_failure(Title, "Approve is denied for the tools") :-
    secdeva_test_expectTools(Title, _, _, "yes", _),
    secdeva_test_card(Title, Document),
    secdeva_test_toolsApproveDenied(Document).

secdeva_test_failure("DT1", "the message about a document without tools is missing") :-
    secdeva_test_card("DT1 Development tools document without tools", Document),
    not transitionDenied(Document, "Approve", "Add at least one development tool before approving.").

secdeva_test_failure("DT2", "the message about missing details is missing") :-
    secdeva_test_card("DT2 Development tools document with a tool without details", Document),
    not transitionDenied(Document, "Approve", "Complete the development tools before approving: 1 tool(s) with missing details.").

secdeva_test_failure(Title, "approved document failure missing") :-
    secdeva_test_expectTools(Title, _, _, _, "yes"),
    secdeva_test_card(Title, Document),
    not base_policyCheckFailure(Document, "Development tools", "Incomplete development tools in an approved document", _).

secdeva_test_failure(Title, "unexpected approved document failure") :-
    secdeva_test_expectTools(Title, _, _, _, "no"),
    secdeva_test_card(Title, Document),
    base_policyCheckFailure(Document, "Development tools", "Incomplete development tools in an approved document", _).

% Tools: hidden in the tree, four required details, and the document shows the
% failures of its tools. An archived tool has no failures and is not counted.

secdeva_test_tool(Document, Tool) :-
    secdeva_test_expectTools(Title, _, _, _, _),
    secdeva_test_card(Title, Document),
    parent(Tool, Document),
    base_projectCardType(Tool, "secdeva/cardTypes/developmentTool").

secdeva_test_failure(Title, "tool is not hidden in the tree") :-
    secdeva_test_expectTools(Title, _, _, _, _),
    secdeva_test_card(Title, Document),
    secdeva_test_tool(Document, Tool),
    not hiddenInTreeView(Tool).

secdeva_test_failure("DT2", "expected 4 missing details on the tool") :-
    secdeva_test_card("DT2 Development tools document with a tool without details", Document),
    secdeva_test_tool(Document, Tool),
    not 4 #count { Title : base_policyCheckFailure(Tool, "Development tools", Title, _) } 4.

secdeva_test_failure("DT2", "the document does not show the failures of the tool") :-
    secdeva_test_card("DT2 Development tools document with a tool without details", Document),
    not base_policyCheckFailure(Document, "Development tools", "Approved version is a required field", _).

secdeva_test_failure("DT3", "the fixture does not have two tool cards") :-
    secdeva_test_card("DT3 Development tools document with a complete tool and an archived tool", Document),
    not 2 #count { Tool : secdeva_test_tool(Document, Tool) } 2.

secdeva_test_failure("DT3", "unexpected failures on a tool") :-
    secdeva_test_card("DT3 Development tools document with a complete tool and an archived tool", Document),
    secdeva_test_tool(Document, Tool),
    base_policyCheckFailure(Tool, _, _, _).

secdeva_test_failure("DT3", "unexpected development tool failures on the document") :-
    secdeva_test_card("DT3 Development tools document with a complete tool and an archived tool", Document),
    base_policyCheckFailure(Document, "Development tools", _, _).

% The tools of an archived document are not checked, so the tool and the
% document have no failures about the tools.

secdeva_test_failure("DT5", "the fixture is not archived") :-
    secdeva_test_card("DT5 Archived development tools document with a tool without details", Document),
    not field(Document, "workflowState", "Archived").

secdeva_test_failure("DT5", "the fixture does not have one tool card") :-
    secdeva_test_card("DT5 Archived development tools document with a tool without details", Document),
    not 1 #count { Tool : secdeva_test_tool(Document, Tool) } 1.

secdeva_test_failure("DT5", "unexpected failures on a tool of an archived document") :-
    secdeva_test_card("DT5 Archived development tools document with a tool without details", Document),
    secdeva_test_tool(Document, Tool),
    base_policyCheckFailure(Tool, "Development tools", _, _).

secdeva_test_failure("DT5", "unexpected development tool failures on an archived document") :-
    secdeva_test_card("DT5 Archived development tools document with a tool without details", Document),
    base_policyCheckFailure(Document, "Development tools", _, _).

% The tools of an approved or archived document are locked, like the document:
% the content, the title, the five fields, the transitions "Archive" and
% "Restore", and the removal of the card. The tools of a draft are not locked.

secdeva_test_expectLock("DT2 Development tools document with a tool without details", "no").
secdeva_test_expectLock("DT4 Approved development tools document with a tool without details", "yes").
secdeva_test_expectLock("DT5 Archived development tools document with a tool without details", "yes").

secdeva_test_lockTool(Title, Tool) :-
    secdeva_test_expectLock(Title, _),
    secdeva_test_card(Title, Document),
    secdeva_test_tool(Document, Tool).

secdeva_test_failure(Title, "the fixture has no tool for the lock tests") :-
    secdeva_test_expectLock(Title, _),
    not secdeva_test_lockTool(Title, _).

secdeva_test_failure(Title, "the document of the lock test is not locked by base") :-
    secdeva_test_expectLock(Title, "yes"),
    secdeva_test_card(Title, Document),
    not base_documentLocked(Document, _).

secdeva_test_failure(Title, "the content of the tool is not locked") :-
    secdeva_test_expectLock(Title, "yes"),
    secdeva_test_lockTool(Title, Tool),
    not editingContentDenied(Tool, _).

secdeva_test_failure(Title, "expected 6 locked fields on the tool") :-
    secdeva_test_expectLock(Title, "yes"),
    secdeva_test_lockTool(Title, Tool),
    not 6 #count { Field : editingFieldDenied(Tool, Field, _) } 6.

secdeva_test_failure(Title, "the title of the tool is not locked") :-
    secdeva_test_expectLock(Title, "yes"),
    secdeva_test_lockTool(Title, Tool),
    not editingFieldDenied(Tool, "title", _).

secdeva_test_failure(Title, "the approved version of the tool is not locked") :-
    secdeva_test_expectLock(Title, "yes"),
    secdeva_test_lockTool(Title, Tool),
    not editingFieldDenied(Tool, "secdeva/fieldTypes/developmentToolVersion", _).

secdeva_test_failure(Title, "Archive of the tool is not denied") :-
    secdeva_test_expectLock(Title, "yes"),
    secdeva_test_lockTool(Title, Tool),
    not transitionDenied(Tool, "Archive", _).

secdeva_test_failure(Title, "Restore of the tool is not denied") :-
    secdeva_test_expectLock(Title, "yes"),
    secdeva_test_lockTool(Title, Tool),
    not transitionDenied(Tool, "Restore", _).

secdeva_test_failure(Title, "the removal of the tool is not denied") :-
    secdeva_test_expectLock(Title, "yes"),
    secdeva_test_lockTool(Title, Tool),
    not deletingCardDenied(Tool, _).

secdeva_test_toolLockRule(Tool) :- editingContentDenied(Tool, _).
secdeva_test_toolLockRule(Tool) :- editingFieldDenied(Tool, _, _).
secdeva_test_toolLockRule(Tool) :- transitionDenied(Tool, _, _).
secdeva_test_toolLockRule(Tool) :- deletingCardDenied(Tool, _).

secdeva_test_failure(Title, "the tool of a draft is locked") :-
    secdeva_test_expectLock(Title, "no"),
    secdeva_test_lockTool(Title, Tool),
    secdeva_test_toolLockRule(Tool).

secdeva_test_failure("DT4", "the lock message does not name the approved document") :-
    secdeva_test_lockTool("DT4 Approved development tools document with a tool without details", Tool),
    not editingContentDenied(Tool, "You cannot edit the tools of an approved document. Reopen the document first.").

secdeva_test_failure("DT5", "the lock message does not name the archived document") :-
    secdeva_test_lockTool("DT5 Archived development tools document with a tool without details", Tool),
    not editingContentDenied(Tool, "You cannot edit the tools of an archived document. Reopen the document first.").

% A tool that changed after the last review of a draft. The review tasks of
% DT6, DT7, and DT8 are closed at 20:00. The tool of DT6 was changed at 21:00,
% the tool of DT7 was not changed after its creation, and the tool of DT8 was
% archived at 21:00. The document cards were not changed after the review, so
% the notification of base does not show.

secdeva_test_expectChanged("DT6 Development tools document with a tool changed after the review", "yes").
secdeva_test_expectChanged("DT7 Development tools document with a tool not changed after the review", "no").
secdeva_test_expectChanged("DT8 Development tools document with a tool archived after the review", "yes").

secdeva_test_toolsChangedNotification(Document) :-
    notification(Document, "Development tools", "Tools changed after the review", _).

secdeva_test_failure(Title, "fixture not found") :-
    secdeva_test_expectChanged(Title, _),
    not secdeva_test_card(Title, _).

secdeva_test_failure(Title, "the fixture has no current review") :-
    secdeva_test_expectChanged(Title, _),
    secdeva_test_card(Title, Document),
    not base_documentCurrentReview(Document, _).

secdeva_test_failure(Title, "the fixture does not have one tool card") :-
    secdeva_test_expectChanged(Title, _),
    secdeva_test_card(Title, Document),
    not 1 #count { Tool : parent(Tool, Document),
                          base_projectCardType(Tool, "secdeva/cardTypes/developmentTool") } 1.

secdeva_test_failure(Title, "the document card changed after the review") :-
    secdeva_test_expectChanged(Title, _),
    secdeva_test_card(Title, Document),
    notification(Document, "Document control", "Changed after the review", _).

secdeva_test_failure(Title, "the notification about changed tools is missing") :-
    secdeva_test_expectChanged(Title, "yes"),
    secdeva_test_card(Title, Document),
    not secdeva_test_toolsChangedNotification(Document).

secdeva_test_failure(Title, "unexpected notification about changed tools") :-
    secdeva_test_expectChanged(Title, "no"),
    secdeva_test_card(Title, Document),
    secdeva_test_toolsChangedNotification(Document).

% A document without a closed review, and an approved document, do not show
% the notification.
secdeva_test_failure(Title, "notification about changed tools without a current review of a draft") :-
    secdeva_test_expectTools(Title, _, _, _, _),
    secdeva_test_card(Title, Document),
    secdeva_test_toolsChangedNotification(Document).

% The control in the projects. "Test project" has the control in scope.
% "Layered test project" has the control out of scope, with the assessment
% overridden to "ok". The override must not make the tools managed.

secdeva_test_project(Title, Project) :-
    secdeva_test_card(Title, Project),
    base_projectCardType(Project, "secdeva/cardTypes/project2").

secdeva_test_failure("Test project", "the activity is not found") :-
    secdeva_test_project("Test project", Project),
    not secdeva_developmentToolsControl(Project, _).

secdeva_test_failure("Test project", "the development tools are not managed") :-
    secdeva_test_project("Test project", Project),
    not secdeva_developmentToolsManaged(Project).

secdeva_test_failure("Layered test project", "the activity is not found") :-
    secdeva_test_project("Layered test project", Project),
    not secdeva_developmentToolsControl(Project, _).

secdeva_test_failure("Layered test project", "the activity is not marked as not needed") :-
    secdeva_test_project("Layered test project", Project),
    secdeva_developmentToolsControl(Project, Control),
    not field(Control, "workflowState", "Not needed").

secdeva_test_failure("Layered test project", "the assessment of the activity is not overridden") :-
    secdeva_test_project("Layered test project", Project),
    secdeva_developmentToolsControl(Project, Control),
    not field(Control, "base/fieldTypes/assessment", "ok").

secdeva_test_failure("Layered test project", "the development tools are managed with an activity that is not needed") :-
    secdeva_test_project("Layered test project", Project),
    secdeva_developmentToolsManaged(Project).

secdeva_test_failure("Projects", "a test project is missing") :-
    not 2 #count { Project : secdeva_test_project("Test project", Project);
                   Project : secdeva_test_project("Layered test project", Project) } 2.

% The document is evidence of the control of its own project only.

secdeva_test_failure("DT3", "the document is not evidence of the activity") :-
    secdeva_test_card("DT3 Development tools document with a complete tool and an archived tool", Document),
    secdeva_test_project("Test project", Project),
    secdeva_developmentToolsControl(Project, Control),
    not link(Document, Control, "ismsa/linkTypes/evidences").

secdeva_test_failure("DT3", "the document is evidence of the activity of another project") :-
    secdeva_test_card("DT3 Development tools document with a complete tool and an archived tool", Document),
    secdeva_test_project("Layered test project", Project),
    secdeva_developmentToolsControl(Project, Control),
    link(Document, Control, "ismsa/linkTypes/evidences").

secdeva_test_failure("DT2", "a document outside a project is evidence of an activity") :-
    secdeva_test_card("DT2 Development tools document with a tool without details", Document),
    link(Document, _, "ismsa/linkTypes/evidences").

% The control is in a template of its own, and the template is a part of the
% secure development library for the register of the design controls.

secdeva_test_failure("Library", "the library part of the activity is missing") :-
    not secdeva_installableExtension(
        "secdeva_register_design-controls",
        "the secure development library",
        "secdeva/templates/secureDevelopmentTools",
        _).

secdeva_test_failure("Library", "the template does not have the activity") :-
    not secdeva_test_templateControl.

secdeva_test_templateControl :-
    field(Control, "base/fieldTypes/identifier", "secdeva_control_manage-development-tools"),
    field(Control, "cardType", "ismsa/cardTypes/internalControl"),
    not projectCard(Control).

% Like the other controls of the module, the control has a review month, in
% the template and in the projects.
secdeva_test_failure("Library", "an activity Manage development tools has no review month") :-
    field(Control, "base/fieldTypes/identifier", "secdeva_control_manage-development-tools"),
    field(Control, "cardType", "ismsa/cardTypes/internalControl"),
    not field(Control, "base/fieldTypes/reviewMonth", _).

% Results

result((Subject, Reason)) :- secdeva_test_failure(Subject, Reason).

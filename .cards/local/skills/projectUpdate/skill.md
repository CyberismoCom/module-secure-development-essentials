# Update a development project to the current template

A development project (card type `secdeva/cardTypes/project2`) keeps the cards of the template version that it was created from. The content of most cards comes from reports, so it changes when the module is updated. This skill covers the rest. The list below shows what each project needs.

Work on one project at a time. Before you change anything, tell the user what you will change, and ask them to confirm. Do not change text that the user wrote without asking.

## The projects that need an update

{{#each results}}
### {{{this.title}}} (`{{this.key}}`)

{{#if this.registersToMove}}
**Phase registers to move.** Move each register under its phase with `move_card`, and then set its title to "Activities" with `edit_card_metadata`:

{{#each this.registersToMove}}
- `{{this.key}}` "{{{this.title}}}" under the phase `{{this.phase.key}}` "{{{this.phase.title}}}"
{{/each}}

{{/if}}
{{#if this.titlesToUpdate}}
**Titles to update.** The template renamed these activities. Set the new title with `edit_card_metadata`:

{{#each this.titlesToUpdate}}
- `{{this.key}}` "{{{this.title}}}" to "{{{this.newTitle}}}"
{{/each}}

{{/if}}
{{#if this.fieldsToSet}}
**Settings to set.** These fields have no value. Set the value of the template with `edit_card_metadata`:

{{#each this.fieldsToSet}}
- `{{this.card}}`: `{{this.field}}` to `{{this.value}}`
{{/each}}

{{/if}}
{{#if this.projectCardOutdated}}
**The project card.** The card has the content of an earlier template. Update it as described in "Update the project card" below.

{{/if}}
{{#if this.removedTemplateCards}}
**Pages that the template no longer has.** Ask the user whether to remove them, as described in "Remove the old pages" below:

{{#each this.removedTemplateCards}}
- `{{this.key}}` "{{{this.title}}}"
{{/each}}

{{/if}}
{{#if this.oldCardTypes}}
**Registers with an old card type.** These registers have the card type `secdeva/cardTypes/register` of the template before v1.6.1. No tool can change the card type of a card. Tell the user that the rules of the module do not find these registers by their card type, so, for example, the phase registers stay under the internal controls register. Do not try to fix this.

{{#each this.oldCardTypes}}
- `{{this.key}}` "{{{this.title}}}", which now has the card type `{{this.currentCardType}}`
{{/each}}

{{/if}}
{{/each}}
## The button

The phase registers, the titles, and the settings need no decision. The page of the internal controls register (identifier `secdeva_register_internal-controls`) has the button "Update the project", which makes all these changes in one click. If the user prefers, ask them to click it, and then get the skill again to see what is left.

## Update the project card

In the current template, the project card shows the guided set-up while the card is in the state Draft, and the dashboard after it. The earlier templates had text that the users completed: the scope, the security objectives, the stakeholders, the success metrics, the milestones, the adoption step, and the activation.

1. Read the content of the project card with `get_card`.
2. Find the text that the user wrote. The earlier template marked the text for the user with `#TODO: ...#`. A section that still has only its `#TODO` text, and the fixed instructions of the template (for example "Set the owner of this card to the person who is responsible ...", the adoption step text, the milestone tips, and "Once you have filled in this template ..."), are not the text of the user. The `field` macros of the owner, the adoption step, and the adoption step justification are not text either: the dashboard shows these fields.
3. If the user wrote text, keep it. The section "The scope of this secure development project" asked for what the product is, who it serves, and its value. The current project card has the field `secdeva/fieldTypes/description` for this, in one or two sentences, so propose to set the field to that text, shortened if needed. For the other text, show it to the user and propose to keep it on a new page "Project description" under the project card: `create_card(template="base/templates/page", parentKey="<project>")`, then set the title with `edit_card_metadata` and the content with `edit_card_content`. Keep the headings of the user. The intended purpose and the scope of the product also fit the security context document of the activity "Document product security context". Mention it, but do not move text there without asking.
4. Replace the content of the project card with `edit_card_content`. The content must be exactly:

```
\{{#report}}
  "name": "secdeva/reports/projectSetUp"
\{{/report}}

\{{#report}}
  "name": "secdeva/reports/projectDashboard"
\{{/report}}
```

5. Set the field `secdeva/fieldTypes/guidedSetUp` of the project card with `edit_card_metadata`. The field is a boolean: give the value `true` or `false`, not a string. If the card is not in the state Draft, set it to `false`: the project is in use, and the card shows the dashboard. If the card is in Draft, ask the user. With `true`, the card shows the guided set-up, and the tree shows only the project card until the set-up is done. With `false`, the card shows the dashboard. The project no longer needs this step when the field has a value.

## Remove the old pages

The current template has no page "Getting started", and the project card shows what the page "Status & next steps" showed. Both pages show reports and contain no text of the user. Old links to "Status & next steps" open the project card when the page is gone.

1. Check with `list_cards` or `get_card` that the page has no child cards. If it has, ask the user where to move them, and move them with `move_card` first.
2. Ask the user whether to remove the page. Remove it with `remove_card` only when they confirm. The removal cannot be undone.

## Check the result

Get this skill again. A project is not listed when nothing that a tool can change is left. Registers with an old card type alone do not list a project, because no tool can change them.

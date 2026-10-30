# Submission Round Greeting

The user requests no opening mascot greeting when opening a word round from
Grading results. Carry a presentation-only `showGreeting=false` query through
the existing round route. Default entry behavior remains unchanged.

Journey: Grading results -> selected server round -> Back to Grading results.
Loading, errors, server scores, replay and feedback behavior remain unchanged.
No business states, grading rules or backend calls are added.

Plan: update the report link, route builder and page greeting guard; test the
report link and both greeting modes, then format and run scoped checks.

## Direct Result Presentation

Follow-up: the submitted-word link also carries `view=result`. Before the first
server response, show the result title and report-shaped skeleton, without
practice controls or active-round exit confirmation. Network failure retains
the result title and existing retry action. Completed data renders the existing
report in place. Backend state still wins if a round is not completed, and an
explicit replay still enters normal practice. No local result is fabricated.

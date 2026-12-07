# Question clues — 4.10.0

Every floor has five question groups matching the supplied Worked Answers.pdf.
Each group has a Check question button, its own incorrect-check counter and a
targeted clue. A group may contain multiple answer fields, such as the two
companion energies plus the element selections in floor 5 question 2.

1. Read the floor's three required records.
2. Complete a question and select Check question.
3. A correct group receives confirmation. An incorrect group records one check.
4. On the third incorrect check, its authored clue appears immediately below
   the question and is copied to the notebook.
5. Correct the answer and submit the complete floor to unlock the next floor.

A blank number or an unselected dropdown leaves the counter unchanged. A
nonempty invalid numerical answer counts as an incorrect check. Checkboxes are
assessed together with their question's other fields. Missing required evidence,
a map not yet acquired, or incomplete follow-up acquisition returns a reminder
without spending a check. Selecting a failing probe or requesting an invalid
follow-up setting records an incorrect check against the acquisition question.

Full-floor submission also checks each completed question. Every incorrect
completed group gains one check per submission; correct groups gain none.
The counter caps at three, and the same clue stays available thereafter.
Other questions have independent counters. The existing optional manual hints
and teaching notes also remain accessible.

The countdown runs during checks and clue reading. There is no extra time
deduction for a wrong answer or an unlocked clue.

Counters and revealed clues save with progress. Unlocked clues stay visible when
the question panel is reopened and appear in notebook records. Typed form drafts
keep the existing within-session behavior. Restart clears the investigation,
question counters, clues and PI countdown after confirmation.

Implementation uses the same validators and tolerances for individual checks
and full-floor approval. Individual checks never accept a floor, update fitted
material values, acquire data or unlock another floor. Definitions and targeted
clues are in data/question_help.json.

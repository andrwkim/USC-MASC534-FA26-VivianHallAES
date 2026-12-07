# Update the floor questions in the existing repository

The target repository is andrwkim/USC-MASC534-FA26-VivianHallAES.
This complete project implements the question set in Worked Answers.pdf.
The update was prepared from the supplied version 4.9.0 project.

## Commit and push with GitHub Desktop

1. Close the running game and extract the downloaded update ZIP.
2. In GitHub Desktop, select USC-MASC534-FA26-VivianHallAES.
3. Choose Repository > Show in Explorer to open that repository's local folder.
4. Open the extracted USC-MASC534-FA26-VivianHallAES folder. Select all its
   contents and copy them into the local repository folder. Merge the folders
   and replace the updated files. Keep project.godot beside scripts, scenes,
   data and assets.
5. Return to GitHub Desktop. The Changes tab shows the updated files.
6. In Summary (required), type Match floor questions to worked-answer guide.
7. Click Commit to main, then click Push origin.
8. Use Repository > View on GitHub to confirm that README.md shows version
   4.10.0 and docs/QUESTION_SET.md contains the new questions.

The outer CHANGED_FILES.txt lists the changes from the supplied 4.9.0 package.
GitHub Desktop lets you review differences alongside any of your own local edits.

## Play the current questions

Import project.godot from the local repository folder in Godot and press F5.
Existing progress loads through the same save location. Completed floors retain
their completed status. The existing Restart command, with its confirmation,
starts a new run of all 35 current questions and the two-hour countdown.

## Where to edit a future question

| Change | File |
|---|---|
| Question wording, group membership and targeted clue | data/question_help.json |
| Answer-field labels, dropdown choices and case inputs | data/case.json |
| Scientific answer checks | scripts/case_rules.gd, scope_rules.gd and diagnosis_rules.gd |
| Expected regression answers | tests/answers.json |
| Readable question list and answer guide | docs/QUESTION_SET.md and docs/ANSWER_KEY.md |

Changing wording does not update a numerical answer check automatically. Update
the appropriate check and fixture when changing the physical question or dataset.

This environment has no authenticated GitHub account. Publishing the prepared
update requires the commit and push steps above from your computer.

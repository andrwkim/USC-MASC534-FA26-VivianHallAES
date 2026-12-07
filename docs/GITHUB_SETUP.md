# Publish a new repository from Windows

The suggested repository name is vivian-hall-aes. This package contains the
complete version 4.8.1 project, a Godot .gitignore and a repository README.

## Create the repository

1. Install GitHub Desktop and sign in to your GitHub account.
2. Choose File > New repository.
3. Enter vivian-hall-aes as the name. Choose a local parent folder, such as
   Documents/GitHub, and create the repository.
4. In File Explorer, open that newly created repository folder. Copy all contents
   of this package's vivian-hall-aes folder into it, including .gitignore and
   .gitattributes. Accept replacement of an initial README if asked.
5. In GitHub Desktop, enter Add Vivian Hall AES game as the commit summary and
   choose Commit to main (or the current branch shown).
6. Select Publish repository. Confirm the account and name. Keep this code private
   checked for a private repository, then select Publish Repository.
7. Choose Repository > View on GitHub to confirm the files are present.

Sources
- https://docs.github.com/en/desktop/overview/creating-your-first-repository-using-github-desktop
- https://docs.github.com/en/desktop/adding-and-cloning-repositories/adding-an-existing-project-to-github-using-github-desktop
- https://desktop.github.com/download/

## Check the project root

Your GitHub repository's top-level file list should include project.godot and
the scripts, scenes, data and assets folders. Verify that scripts/diagnosis_rules.gd
is present. This layout gives Godot the resource paths the code expects.

## Work on the game afterward

Import project.godot from your local repository folder in Godot. Save edits there,
then use GitHub Desktop to commit changes and Push origin. Teammates can clone
the repository, import their local project.godot and run it with F5.

The .gitignore excludes Godot's generated cache and local export folders. The
package keeps .gd.uid files, source assets and .import sidecars in the project.

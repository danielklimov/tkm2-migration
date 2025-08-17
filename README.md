# Data Migration #

This directory contains scripts, documents etc. that are required
for Istiqdam data migration.

## Directory Structure ##


FOLDER     | DESCRIPTION
-----------|-------------------------------------
[dist](dist) | 'Distribution'. It contains one final migration script.
[src](src)   | Transformations scripts (SQL).
[tests](tests) | Various tests and experimental code.
[utils](utils) | Utility scripts. Contains one python script to generate the final migration script.



## Git Flow ##

Branching:

```

stage
 |
 +--feature-IST-3457-migration
    |
    +--feature-IST-3501-quota
    |
    +--feature-IST-3502-visa
    |
    +-- ...etc

```

The main branch used for creating migration scripts is `feature-IST-3457-migration`.
For each jira ticket you are working on, create a new branch called as in the
image above. When you are finished with the ticket, merge your branch
back to `feature-IST-3457-migration`. 

At some point in future this branch will be merged to demo, uat and prod, but not now.

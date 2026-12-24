# Why play another battle?

The design target is a player leaving with a specific idea they want to try next. Session length alone can't distinguish enjoyment from grind or confusion.

## Evidence and design decisions

* [Ryan, Rigby and Przybylski, The Motivational Pull of Video Games (2006)](https://selfdeterminationtheory.org/SDT/documents/2006_RyanRigbyPrzybylski_MandE.pdf). Across four studies, perceived autonomy and competence were associated with enjoyment. Intuitive controls matter for feeling effective. The multiplayer work also highlights relatedness. In Iron Front, three visible offers let the player weigh a good matchup against a valuable future combo. Powers use existing commands so mastery carries across modes. A single-player archive doesn't address social connection.
* [Juul, Fear of Failing?](https://www.jesperjuul.net/text/fearoffailing/). A setback can reveal depth and prompt players to revise their strategy. The cost of failure is a separate design decision. Keep the prior wins, preserve the route choices, show a tactical suggestion, and allow a refit. A player who loses to artillery can try a different opponent or learn to time Sprint against the same barrage.
* [Hunicke, LeBlanc and Zubek, MDA (2004)](https://users.cs.northwestern.edu/~hunicke/MDA.pdf). This design framework connects rules to behavior and experience. For example, making Sprint grant a barrier changes the decision to retreat. With Reprisal it can pay to sprint into enemy fire, expose the attackers and focus them down. Discovering that tactic is the intended payoff. The framework itself is not evidence that players enjoy this implementation.
* [Yee, Motivations for Play in Online Games (2006)](https://www.nickyee.com/pubs/Yee%20-%20Motivations%20(2006).pdf). Achievement, social play and immersion describe different motivations in an MMO sample. The categories suggest offering multiple goals. Race a personal best, complete a faction collection, or experiment with an unusual build. The study cannot estimate how many solo RTS players will prefer each.

## What carries over

During a fight, successful timing can feed another command. Between battles, a permanent discovery enters the faction archive and the power stays equipped for the run. After the fifth victory the temporary build ends. The crown lets the player guarantee one discovered power among future opening choices. A pin replaces an offer, so a returning player gains control without a sixth power. The opening route sequence changes after a crown. There is no daily reset, expiring reward or penalty for taking time away.

## How to check whether it works

1. Watch new players choose a route without coaching. Ask them to predict the objective, danger and reward. Record wrong predictions and time spent looking for controls.
2. After a defeat ask what they would change. Watch whether they actually reposition, refit or change routes. Repeated identical defeats with no explanation indicate a feedback problem.
3. Compare voluntary second runs and later returns against the earlier build with similar players and equal free time. Ask whether they came back for a tactic, a collection goal or only currency. Track reported frustration and whether players felt comfortable stopping. No tracking is built into this release.
4. Compare picks, wins and abandoned runs by faction, stage and tier. Investigate a dominant opener before adding more powers. Best time counts winning battles only and pools difficulties within a faction, so it is unsuitable for competitive rankings.

The automated Standard boss comparison in game/tests/trial_balance.gd uses three fixed paths and three final routes per faction. It simulates the final battle only. The opening four wins are fixtures. Idle teams won 0 of 27. Focus fire, signature abilities, rally, commit and strikes won 2 of 9 Foundry, 5 of 9 Communion and 4 of 9 Court battles. These deterministic scenarios test whether orders can change outcomes. They cannot establish human win rates, balance across all builds, or long-term engagement.

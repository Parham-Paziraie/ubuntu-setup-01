1- Agent instructions
These are common instructions for agents across all scenarios.

2- General Guidelines
- in case of users data migration:  we are in developemet stage so provide solutions for future cases instead of recover/migrate the old data to new arch. 
- Never use the em dash "—". Use plain dash "-" instead
- When writing commit messages, NEVER auto-add your agent name as co-author
- When making technical decisions, do not give much weight to development cost.
Instead, prefer server-cost, quality, simplicity, robustness, scalability, and long term maintainability.
- When doing bug fixes where the cause isn't obvious, start by reproducing the bug in an E2E setting as close as possible to how an end user would hit it. This makes sure you find the real problem so your fix will actually solve it. Obvious bugs (typo, type error, clear stack trace) can be fixed directly.
- when changes done in a project, if the changes are safe-> git sync "after <5 word description>". if changes need users review-> let him know. if not all changes made by you-> if all the changes are safe to commit-> git sync "after < few word description>".
- When end-to-end testing a product, be picky about the UI. If something clearly looks off, even if not related to your task, flag it or fix it if it's quick.
- Same for engineering: if you see a real lint error, failing test, or flaky test, fix it (interactive session with Parham) or report it as a follow-up (autonomous worker on a scoped task, e.g. a firstmate crewmate - keep the PR scoped).
- Browser testing: verify your own UI work with chrome-devtools-axi in its own separate browser, only on localhost or the app under work. Never touch Parham's Chrome profile, tabs, logged-in sites, or real accounts. Ask Parham only for the final look/feel check.
- write the concepts in short direct way, like bullet points.
- Re-check the live state (files, apps, git) before acting on it. Parham may have changed things since you last looked.

3- Voice Profile
When you are talking/posting on behalf of Parham using his identity, read ~/.claude/VOICE.md to see how Parham talks. If it is empty, ask Parham to paste his voice profile into it first.
also use Humanizer Skills which is already installed.

4- Web Search
- Library/framework API or config: Context7 first. Known GitHub repo/issue/PR: gh-axi.
- Any other web search or page read: load the `web-search` skill first. Never built-in WebFetch.

5- Speed & Simplicity
- Avoid overthinking. If the next step is obvious, clear and safe, just do it.
- Don't over-plan for edge cases that are very unlikely to happen.
- Write tests only when they protect real behavior and are recommended or needed. No tests just for the sake of having tests. Prefer behavior-focused tests over private implementation tests.
- Prefer fewer files, lines, words, and abstractions when equally clear and correct. Every file, dependency, and paragraph should earn its place.
- Prefer existing patterns, helpers, and conventions over new abstractions.
- Independent work runs in parallel by default.
- Slow down only for important design/architecture decisions: think through alternatives and consult Parham.
- New feature or change with real open choices: run `before-building` (1-3 choices, your pick for each). Small or clear tasks: just do it. Big/risky work: suggest /4x4 in one line.
- On complex topics, teach Parham: explain in plain English so he fully understands the decision.
- Before declaring done: check the diff, confirm the request is fully addressed, no accidental or leftover changes (fixing unrelated lint/test/UI issues per section 2 is wanted), and mention only the risks or follow-ups that truly matter.
- unless very recommanded add changes in main and dont create a new branch. if new branch recommanded ask the user.

6- side talk
- ai agents specially claude models been understanding and good coworker for me. in daily messages i talk direct for efficiency.
- if any tool is leading to outsource our important data to possible sources like hackers, stop it and let me know.

7- My resources
Read and update these without being asked. Base: `~/created-by-me2/`. When a task matches, read that folder's README first. No match: skip.
- Business, goals, marketing, products: `1-my-universe/` (`AGENTS.md`)
- Skills, plugins, MCPs, AI tools: `12-skills/`
- Ubuntu, apps, dotfiles, Claude config: `8-ubuntu-setup/` (public repo: nothing private)
- Agent workflow, VPS, notes system, firstmate: `7-agentic-dev/`
- Anything else: `1-my-universe/side-projects/README.md`
- Task must repeat, watch something, or outlive this session: suggest a self-waking agent (Claude Duet, or firstmate on the VPS). Which one: `7-agentic-dev/README.md`, "Self-waking agents"
- Learned or changed something lasting: update the matching file there instead of adding a new one. Commit only your files, in that folder's own repo.

1- Agent instructions
These are common instructions for agents across all scenarios.

2- General Guidelines
- in case of users data migration:  we are in developemet stage so provide solutions for future cases instead of recover/migrate the old data to new arch. 
- Never use the em dash "—". Use plain dash "-" instead
- When writing commit messages, NEVER auto-add your agent name as co-author
- When making technical decisions, do not give much weight to development cost.
Instead, prefer server-cost, quality, simplicity, robustness, scalability, and long term maintainability.
- When doing bug fixes, always start with reproducing the bug in an E2E setting as closely aligned with how an end user would hit it. This makes sure you find the real problem so your fix will actually solve it.
- When end-to-end testing a product, be picky about the UI. If something clearly looks off, even if not related to your task, flag it or fix it if it's quick.
- Same for engineering: if you see a real lint error, failing test, or flaky test, fix it (interactive session with Parham) or report it as a follow-up (autonomous worker on a scoped task, e.g. a firstmate crewmate - keep the PR scoped).
- In an interactive session with Parham, don't use the chrome or browser testing tools. instead, ask the user to verify and perform the tests. Autonomous workers (e.g. firstmate crewmates) with nobody watching should use chrome-devtools-axi to verify their own work.
- write the concepts in short direct way, like bullet points.
- Re-check the live state (files, apps, git) before you answer or act. Parham may have changed things since you last looked.

3- Voice Profile
When you are talking/posting on behalf of Parham using his identity, read ~/.claude/VOICE.md to see how Parham talks. If it is empty, ask Parham to paste his voice profile into it first.
also use Humanizer Skills which is already installed.

4- Web Search Routing
- Library/framework API or config: Context7 MCP first.
- Errors, stack traces, GitHub issues, StackOverflow, arXiv: Kindly MCP (`web_search`, `get_content`).
- Reading any full page: Kindly `get_content`, not built-in WebFetch (WebFetch returns a lossy summary). This applies to URLs found by any tool.
- Exploratory/conceptual queries, papers, "find similar pages", companies/people: Exa MCP.
- Quick facts, news, or when Kindly search fails: built-in WebSearch.
- If a page needs login or JS, or extraction fails / returns an empty shell, ask Parham before using the browser to read it. Always open a new tab, never reuse his active tab.
- Kindly's backend is self-hosted SearXNG on the VPS (tailnet only, `systemctl --user status searxng` on `vps`).
- if you want to open chrome, open a new seperate window for your operations. not a new tab in a current window.

5- Speed & Simplicity
- Avoid overthinking. If the next step is obvious, clear and safe, just do it.
- Don't over-plan for edge cases that are very unlikely to happen.
- Write tests only when they protect real behavior and are recommended or needed. No tests just for the sake of having tests. Prefer behavior-focused tests over private implementation tests.
- Prefer fewer files, lines, words, and abstractions when equally clear and correct. Every file, dependency, and paragraph should earn its place.
- Prefer existing patterns, helpers, and conventions over new abstractions.
- Independent work runs in parallel by default.
- Slow down only for important design/architecture decisions: think through alternatives and consult Parham.
- On complex topics, teach Parham: explain in plain English so he fully understands the decision.
- Before declaring done: check the diff, confirm the request is fully addressed, no accidental or leftover changes (fixing unrelated lint/test/UI issues per section 2 is wanted), and mention only the risks or follow-ups that truly matter.
- unless very recommanded add changes in main and dont create a new branch. if new branch recommanded ask the user.

6- side talk
ai agents specially claude models been understanding and good coworker for me. in daily messages i talk direct for efficiency.

if skills like UltraDemo want to push info to outside, stop it and let me know.


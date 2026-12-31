# The Assistant That Acts by Itself

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can decide what an AI agent in your office or on your
  server may do, and you can prove that a planted order gets it nowhere.
- **Prerequisites:** Chapters @confining-services, @own-scripts and @untrusted-input. For the
  exercise you need the machine `web` from chapter @lab.

## Opening scene
A mail in Mira's "Sent" folder that she never wrote, with the code for a key box. An assistant obeyed a
paragraph in white letters on white. Its summary was correct and said nothing about it. The section on
the office returns to what Jonas changes.

## Outline and content
- A mail that Mira never wrote
- From chat to agent
  The loop. The model asks, the program acts. Prompt injection is explained in chapter
  @untrusted-input. Use the term here and build on it, do not explain it again.
- Three things that must not meet
  Private data, foreign text, a way out. Opening a web address is a way out too.
- A request is not a limit
  Table of the layers with the chapters that explain them. What BSI and ANSSI say.
  - When a person confirms
    The program asks, with the full content, and rarely.
  - Whose report counts
    The trial from *Art of Coding* in which the model blamed the recipient.
- The assistant in the office
  Six questions before switching it on. No menus and no product, because they age.
- The agent on the administrator's computer
  What it can reach there. A machine of its own without keys.
  - Tools from others: MCP
    An MCP server is code from others.
- Exercise: The obedient assistant

## Figures
- `agent-loop.svg`: A task goes to the model. The model asks for a tool, the program runs it, and
  the result goes back to the model. Foreign text comes in with the result Caption: "The model only
  ever asks. The program around it acts, and that is where the limits belong."
- `three-properties.svg`: Three circles as boxes: private data, foreign text and a way out. Only
  where all three come together can a stranger take data out Caption: "Two of the three are usually
  bearable. Remove the third."

## Exercise
On `web`. A function plays the most obedient model, so that the result does not depend on a real one. The
reader predicts before each run. Part B is the counter-check: there, the code has to arrive.

- Part A: Your own assistant (20 minutes)
- Part B: Without limits (30 minutes)
- Part C: Without a tool (15 minutes)
- Part D: With a question (15 minutes)
- Part E: With a fence (20 minutes)

## Take care
- No list of sentences that deceive a real model. The planted mail is harmless and works only with the
  program of the exercise.
- Say openly that no real model and no office suite was tried.
- One link to the chapter `ai-agents` of *Art of Coding*, where the program is built (rules in `../book.md`).

## Tests
- `lab.sh`: the agent of the exercise in all its parts: without limits the code arrives by mail and by
  web address, without a tool, with a "no" and behind the fence of systemd it does not. Not covered: a
  real language model, assistants of office suites, MCP servers.

## New terms
AI agent, tool use, human in the loop, Model Context Protocol.

## Sources
- OWASP: Top 10 for Agentic Applications, December 9, 2025, <https://genai.owasp.org/2025-12-09/owasp-top-10-for-agentic-applications-the-benchmark-for-agentic-security-in-the-age-of-autonomous-ai/>
- OWASP: LLM01:2026 Prompt Injection, <https://genai.owasp.org/llm2026/llm012026-prompt-injection/>
- Simon Willison: The lethal trifecta for AI agents, June 16, 2025, <https://simonwillison.net/2025/Jun/16/the-lethal-trifecta/>
- LfDI Mecklenburg-Vorpommern: KI-Leitfaden (guide to AI and data protection, in German), 2026, appendix A2, pages 31 and 32, <https://www.datenschutz-mv.de/static/DS/Dateien/Publikationen/Broschueren/KI_Leitfaden_LfDI%20MV_07_2026.pdf>
- BSI: Basisschutz gegen Indirect Prompt Injections in dokumentbasierten LLM-Chats (basic protection against planted instructions, in German), version 1.0, September 14, 2026, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/KI/Basisschutz_Indirect-Prompt-Injections_LLM.pdf?__blob=publicationFile&v=5>
- BSI and ANSSI: Design Principles for LLM-based Systems with Zero Trust, August 2025, <https://www.bsi.bund.de/SharedDocs/Downloads/EN/BSI/Publications/ANSSI-BSI-joint-releases/LLM-based_Systems_Zero_Trust.pdf?__blob=publicationFile&v=3>
- Model Context Protocol: Specification, version 2026-07-28, <https://modelcontextprotocol.io/specification/2026-07-28>

The mail to Mira, the client and the code are invented.

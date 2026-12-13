
==========================
password_security.py(config.py 624 to 640)
============================
What is PBKDF2?

PBKDF2 stands for Password-Based Key Derivation Function 2.
PBKDF2 = Password-Based Key Derivation Function 2
HMAC = Hash-based Message Authentication Code
SHA-256 = Secure Hash Algorithm 256-bit=32 byte

In simple terms, it is used to securely derive a cryptographic key from a password, and is commonly used for password hashing/storage.
Password-Based Key Derivation Function 2.


PBKDF2 uses three important things:

Plain Text
Password + Salt + Many iterations
↓
PBKDF2
↓
Long cryptographic hash/key


Salting is the process of adding a unique random value to a password before hashing it. It ensures that even if two users have the same password, their stored password hashes will be different, which helps protect against rainbow-table and precomputed hash attacks.

Password leta hai
Account ka salt leta hai
PBKDF2 apply karta hai
Result ko hexadecimal text me return karta hai
PASSWORD_HASH_ALGORITHM = "sha256"
This function takes the user's plain password and account-specific salt, converts both to UTF-8 bytes, and passes them to PBKDF2-HMAC. The hashing algorithm and iteration count come from the application configuration. PBKDF2 performs repeated cryptographic operations to make password guessing expensive. Finally, the binary digest is converted into hexadecimal text using .hex() so it can conveniently be stored and compared during authentication.
=============================================

"password_security.py is used in two places. When the 15 accounts are seeded, each account gets its own salt and only the PBKDF2 hash is stored in user_accounts, never the password. At sign-in, the typed password is hashed again with that account's stored salt, and the result is compared with the stored hash. A match issues a session token; otherwise the API returns the same 401 whether the username or the password was wrong."
===============================================


===================================================
(.venv) PS C:\Users\10878197\Desktop\Gladiator Project\Nexus-main\Project> python run_database_setup.py
database: database/breachwatch.db
  tables: agent_runs, chat_turns, dpo_decisions, llm_calls, security_incidents, user_accounts
  account created  ines        Ines Carvalho         Data Protection Officer
  account created  arjun       Arjun Menon           Data Protection Officer
  account created  katarzyna   Katarzyna Wojcik      Data Protection Officer
  account created  priya       Priya Raghavan        Security Analyst
  account created  tomasz      Tomasz Nowak          Security Analyst
  account created  kadri       Kadri Tamm            Security Analyst
  account created  joao        Joao Ferreira         Security Analyst
  account created  meera       Meera Pillai          Security Analyst
  account created  rasmus      Rasmus Kask           Security Analyst
  account created  ananya      Ananya Kulkarni       Customer Communications Agent
  account created  mateusz     Mateusz Zielinski     Customer Communications Agent
  account created  liis        Liis Saar             Customer Communications Agent
  account created  beatriz     Beatriz Sousa         Customer Communications Agent
  account created  rohan       Rohan Desai           Customer Communications Agent
  account created  marta       Marta Kowalczyk       Customer Communications Agent
  accounts created: 15, already present: 0
==========================================================================================

"There's no sign-up in BreachWatch, so config defines 15 seeded accounts across the three roles: 3 DPOs, 6 Security Analysts and 6 Customer Communications Agents. run_database_setup.py loops over that list, gives each account its own salt, and stores only the hash in user_accounts. It's idempotent, so a second run creates 0 and finds 15 already present. These accounts are used to sign in, their role drives the 401/403 access checks, and their usernames appear in the audit tables so every assessment, decision and chat question can be traced to a person."

=============================================================
permission.py
=============================================================

Request: role_name = "Security Analyst", request_path = "/incidents/ASM-101/decision", request_method = "POST"
USER
 ↓
Dashboard / Swagger
 ↓
POST /auth/signin
 ↓
Password check
 ↓
Authentication successful
 ↓
Session token
 ↓

User sends another API request

Example:
POST /incidents/123/decision
 ↓
Token check
 ↓
User role found
 ↓
permissions.py
 ↓
check_request_permission(
    role,
    path,
    method
)
 ↓
Which AREA?
 ↓
Is role allowed?
 ↓
YES ----------------→ Endpoint runs
NO -----------------→ 403 Forbidden

path    = "/incidents/ASM-101/decision"
trimmed = "/incidents/ASM-101/decision"

method POST hai AND path "/decision" se khatam ho raha hai
   → area = "decision"   (special check se seedha mil gaya, loop chala hi nahi)

allowed = area is not None (True)
          AND "decision" in ROLE_AREA_ACCESS["Security Analyst"]
          → Analyst ke paas decision area nahi hai → False

return {"area": "decision", "allowed": False}


"In BreachWatch AI, the permissions file controls what each user is allowed to do. First, the user logs in and the system identifies the user's role. Then, whenever the user calls an API, the permissions file checks the API path and request method to understand which area the user is trying to access, such as the incident queue, assessment, decision, audit, or chat.

For example, a Security Analyst can view incidents and start an assessment, but cannot make the final decision. If a Security Analyst tries to call the decision API, access is denied with a 403 error. A Data Protection Officer is allowed to use that API.

The important point is that this security check happens in the backend. So even if someone tries to call the API directly using Swagger, Postman, or curl, the same permission check is still applied."


==================================================================================
role and capability and relatred layers
==================================================================================
role and acess field

Capability	DPO	Analyst	Communications
Incident Queue	✅	✅	❌
Incident Detail	✅	✅	❌
Run Assessment	✅	✅	❌
Make Final Decision	✅	❌	❌
Audit Trail	✅	✅	❌
General Response Chat	✅	✅	✅
Internal Incident Status	✅	✅	❌
Customer-facing published notice	✅	✅	✅ after disclosure

1. Incident Queue

What it is: the security team's to-do list of all 350 open incidents, with the most urgent one on top.

What it does:

Puts incidents whose legal reporting clock is running first, ordered by the nearest deadline. Overdue ones go to the very top.
Then lists the incidents with no running clock, ordered by how risky they are for customers (the harm probability).
Shows a short summary for each: harm band (HIGH / MEDIUM / LOW), hours left, the earliest reporting duty, and flags such as "overdue" or "awaiting confirmation".

Why it exists: without it, the loudest case gets attention first, not the most urgent one. No AI call is made, so it's fast and free.

2. Incident Detail

What it is: the full case file for one incident.

What it shows:

The basic facts: hub, affected system, how many people and records, what type of data, and whether it was encrypted.
The analyst notes and any linked campaign incidents.
The harm model result: the risk probability and the band.
The attack model result: the attack type, and how far the notes agree on it.
Which reporting procedures apply and why, every deadline clock, and the hours left.
The effort model estimate, and whether the work can be finished before the earliest deadline.

Why it exists: it puts every fact in one place, calculated by code and ML models. No AI call is made here either.

3. Run Assessment

What it is: asking the AI team to write a proper report on one incident.

What it does:

Five AI agents run one after another: Planner, Harm, Attack, Reporting and Writer, which is 5 LLM calls in total.
They explain the facts and recommend one of three actions. They never calculate or change any number.
The assessment is saved as PENDING_DECISION, and then the workflow stops and waits for the DPO.

Important: at this point nothing has been reported to any regulator, and no customer has been told anything.

4. Make Final Decision

What it is: the DPO's final, legally binding choice.

What it does: the DPO reads the assessment and picks one option, with a written reason:

Choice	What happens next	Final status
Record only	Saved as an internal record	RECORDED
Notify regulator	The regulator filing is written	NOTIFIED
Notify regulator and customers	The customer notice is written, then the regulator filing	NOTIFIED_AND_DISCLOSED

Why it exists: AI recommends, but a human decides. A decision can be made only once; trying again returns a 409 error.

5. Audit Trail

What it is: a permanent record of everything that happened.

What it shows:

Who ran each assessment and when.
What the AI recommended, and what the DPO decided, by whom and why. It highlights when the DPO overrode the recommendation.
Which documents were produced, such as the regulator filing or customer notice.
How many AI calls were made compared with how many were expected.
Recent chat questions and answers, including refusals.

Why it exists: if a regulator or auditor later asks "who decided this, and why?", the answer is already on record.

6. General Response Chat

What it is: a chat assistant that answers questions only from the company's own documents: procedures, policies, standards and playbooks.

What it does:

It searches the documents. The confidential past-incidents casebook is excluded.
It answers using one AI call and shows its sources.
If the documents don't contain the answer, it politely refuses instead of guessing.

Example questions: "What should customers do after a phishing attack?" or "What does the EU procedure require?"

7. Internal Incident Status

What it is: asking about a specific real incident, for example "What is the status of INC-WAW-0042150?"

What it does: the answer comes straight from the database record, not from the AI. It shows whether the incident hasn't been assessed yet, or is pending, recorded, notified, or notified and disclosed.

Why it's protected: this is confidential. If someone without access asks, they get the same refusal whether the incident exists or not, so nobody can find out that a secret incident exists just by asking.

8. Customer-facing Published Notice

What it is: the official message that was sent to affected customers.

What it does: after the DPO chooses "notify regulator and customers", the customer notice is written and published. From then on, a question about that incident is answered with only that published notice. Internal notes, risk scores and investigation details are never shared.

Why it exists: customer support staff need to speak to customers using the approved wording, without seeing the confidential investigation.

The whole flow in one line

Queue (what's urgent) → Detail (all the facts) → Assessment (the AI writes a report and recommends) → Decision (the DPO decides) → Published notice (customers told, if chosen) → Audit (everything recorded). Chat answers document questions at any point.

==============================================================================================================

1. GET /queue — List Incident Queue

What it is: the security team's main to-do list. It returns all 350 open incidents in one ranked list, with the most urgent incident at the top. It is the first screen an analyst or DPO uses to decide where to start. Think of it as triage in a hospital emergency room.

What it does: it puts incidents whose legal reporting clock is running first, ordered by the nearest deadline, with overdue incidents at the very top. Incidents with no running clock come next, ordered by their risk to customers. For each incident it shows a short summary: harm band, hours left, earliest reporting duty, and flags such as "overdue" or "awaiting confirmation". An optional band filter (HIGH / MEDIUM / LOW / ALL) only hides rows; it never changes the order.

Why it exists: without a ranked queue, the loudest incident gets attention first instead of the most urgent one, and deadlines can be missed.

LangGraph: not involved.
ML: the Harm model gives each incident its risk probability and band, which orders the incidents that have no running clock.
RAG: the deadline hours (EU 72h, Significant 24h/72h, India 6h) are read from each procedure's own PDF.
Rules in code: works out which procedures apply, when each clock started, the hours left from the fixed snapshot time, and what is overdue. The queue is ranked once when the API starts.
Database: not involved. The data comes from the cleaned live incident files.
Access: DPO and Security Analyst only. Communications gets 403.

2. GET /queue/{incident_reference} — Get Incident Detail

What it is: the full case file for one incident, such as INC-WAW-0042150. Where the queue gives a one-line summary, this endpoint gives every fact the team needs to understand the incident. It brings data, model results and deadlines together in one place. It is what an analyst reads before deciding to run an assessment.

What it does: it returns the incident's basic facts (hub, system, people and records affected, data types, protection state), the analyst notes, any linked campaign incidents, the harm probability and band, the attack type with how far the notes agree, the procedures that apply and why, every deadline clock with hours left, and the effort estimate with whether the work fits before the earliest deadline. An unknown reference returns a "not in the incident queue" error.

Why it exists: the analyst and DPO need all the facts in one view, calculated the same way every time, without paying for an AI call.

LangGraph: not involved.
ML: all three models. Harm gives the risk, Attack reads the notes and names the incident type, and Effort estimates the hours of work.
RAG: each applicable procedure's deadlines, read from its own PDF.
Rules in code: applicability with written reasons, clock start (first alert or awareness), hours remaining, the 1.5× effort multiplier for sensitive data, the 0.5-hour filing reserve, and the effort-vs-deadline check.
Database: not involved.
Access: DPO and Security Analyst only.

3. POST /assessments — Start Incident Assessment

What it is: the request that asks the AI team to write a proper assessment of one incident. The analyst sends the incident reference and a question such as "Do we need to report this?". The result is a readable report with a recommended action for the DPO. It is the only place where the multi-agent workflow starts.

What it does: it runs five AI agents in order: Planner, Harm, Attack, Reporting and Writer. They explain the facts and recommend one of three actions. The assessment is saved as PENDING_DECISION, and then the workflow stops and waits for the DPO. It returns 201 with an assessment_id (for example ASM-8A903B32390D). Nothing is filed and no customer is told at this stage.

Why it exists: turning many facts into a clear written assessment takes time. The AI writes it quickly, but the final decision stays with a human.

LangGraph: this is where it starts. Five agents make 5 Gemini calls, then the workflow stops at the DPO gate.
ML: the agents receive the three models' results and explain them. They never recalculate.
RAG: the Reporting agent receives the deadlines and the matching passages from the procedure PDFs.
Rules in code: applicability, deadlines and effort vs deadline are worked out before the agents see them.
Database: the assessment is saved as PENDING_DECISION, every AI call is logged, and the paused workflow is saved in checkpoint.db.
Access: DPO and Security Analyst. The question must be at least 5 characters (otherwise 422). If Gemini fails, the API returns 502.

4. GET /incidents — List Incidents

What it is: the list of incidents that have already been assessed. It is different from /queue: the queue shows open incidents still waiting to be handled, while this list shows assessments and what happened to them. It powers the DPO's Decision Queue and the audit view. In Swagger you choose one or more statuses in status_value.

What it does: it returns the saved assessment records that match the chosen status:

Status	Meaning
PENDING_DECISION	Assessment is ready, waiting for the DPO
RECORDED	DPO chose "record only"
NOTIFIED	DPO chose "notify regulator"
NOTIFIED_AND_DISCLOSED	DPO chose "notify regulator and customers"

Each record includes the incident, harm band, attack type, earliest deadline, AI recommendation, and, once decided, the decision, who made it, why and when.

Why it exists: the DPO needs to see what is waiting for a decision, and anyone reviewing later needs to see what was decided.

LangGraph: not run again. It only shows what the workflow already produced.
ML: not run again. It shows the saved results.
RAG: not involved.
Rules in code: filters by status.
Database: the main source. Everything comes from the saved assessment and decision records.
Access: DPO and Security Analyst. Communications gets 403.

5. POST /incidents/{assessment_id}/decision — Submit DPO Decision

What it is: the human approval step of BreachWatch. The AI has already written the assessment and recommended an action, and the workflow is paused at the DPO gate. Here the Data Protection Officer makes the final, legally binding choice. It is the only place where the company decides whether to tell a regulator or customers.

What it does: the DPO sends the assessment_id, one of three decisions, and a written reason. The paused workflow then resumes:

Record only: saved as an internal record. 5 AI calls in total, and the status becomes RECORDED.
Notify regulator: the regulator filing is written. 6 AI calls in total, and the status becomes NOTIFIED.
Notify regulator and customers: the customer notice is written first, then the regulator filing. 7 AI calls in total, and the status becomes NOTIFIED_AND_DISCLOSED.

It then saves the decision, who made it, the reason, the time and any documents written, and marks the run COMPLETE.

Why it exists: reporting to authorities and telling customers is a legal decision, not a prediction. The AI can explain and recommend, but an authorised human must decide and take responsibility.

LangGraph: reloads the paused workflow from checkpoint.db and resumes after the DPO gate. It runs 0, 1 or 2 more agents depending on the decision.
ML: not run again. The documents use the model results already stored in the assessment.
RAG: the customer notice gets "what customers should do" steps from the matching playbook PDF. The final report due date (for example, 1 month after filing) also comes from the procedure PDF.
Rules in code: the decision must be one of the 3 allowed values and the reason at least 10 characters (otherwise 422). The customer notice is always written before the regulator filing. The final status is chosen from the decision.
Database: saves the decision in dpo_decisions, updates the assessment's status and documents, and logs every new AI call in llm_calls.
Access: DPO only, because a POST ending in /decision maps to the decision area. Analysts and Communications get 403. An unknown ID returns 404, deciding twice returns 409, and a Gemini failure returns 502.

6. GET /incidents/{assessment_id}/calls — Get Call Budget

What it is: a check of how many AI (Gemini) calls one assessment used. It compares the number actually made with the number expected. It is a cost and audit control. It proves the agents did not make extra AI calls.

What it does: it counts the logged calls for that assessment and shows the expected number for its stage:

Stage	Expected calls
Waiting for the DPO	5
Record only	5
Notify regulator	6
Notify regulator and customers	7

Why it exists: AI calls cost money and time. The team needs proof that every assessment stayed within its budget.

LangGraph: made the calls earlier. This endpoint does not run it.
ML: not involved.
RAG: not involved.
Rules in code: looks up the expected number from config.
Database: the main source. It counts the rows in the llm_calls table.
Access: DPO and Security Analyst. An unknown ID returns 404.

7. POST /chat/ask — Ask Response Assistant

What it is: a chat assistant that answers questions using only the company's own documents. These are the reporting procedures, policies, standards and playbooks. It never answers from general internet knowledge. All three roles can use it.

What it does: it reads your last 3 chat turns for context, searches the documents (the confidential past-incidents casebook is excluded), and makes one Gemini call that sorts the question and writes the answer:

Procedure, regulation or customer advice: answered from the documents, with sources shown.
Out of scope, or no close match (distance above 0.6): a polite refusal, with no guessing.
Incident status (a named incident): answered by the service from the database record, based on role. Analysts and DPOs get the status. Communications gets the same refusal whether the incident exists or not, until customers have been told; after that it gets only the published notice.

Why it exists: staff need quick, correct answers from approved company documents, without any risk of the AI inventing rules or leaking secret incidents.

LangGraph: not involved. This is a separate, simple flow.
ML: the three incident models are not involved. Only the embedding model is used for document search.
RAG: the main source. ChromaDB finds the relevant document passages.
Rules in code: relevance limit, casebook exclusion, role-based incident status, and the same refusal for secret and unknown incidents.
Database: every question and answer is saved in chat_turns, refusals included. Incident status answers come from the saved records.
Access: all three roles. The question must be at least 3 characters.

8. GET /chat/turns — List Own Chat Turns

What it is: your personal chat history. It shows only the questions you asked and the answers you received. Nobody else's chat appears here. The dashboard uses it to show your conversation in the chat page.

What it does: it identifies you from your session token and returns your recent questions and answers from the database, up to 20 at a time. Each turn shows the question, the answer, its type and its sources.

Why it exists: users need to see their earlier answers, and the chat page needs them to keep the conversation on screen.

LangGraph: not involved.
ML: not involved.
RAG: not involved. No new search is made.
Rules in code: filters to the signed-in user and applies the 20-turn limit.
Database: the main source (chat_turns).
Access: all three roles, each seeing only their own turns.

9. GET /audit/chat-turns — List Recent Chat Turns

What it is: the oversight view of the chat assistant. It shows recent questions and answers from all users, not just yours. It lets the team check what was asked, what was answered and what was refused. It is part of the audit trail.

What it does: it returns the most recent chat turns across everyone: 25 by default, up to 200. Each turn shows who asked, what was asked, the answer type, the answer, and whether it was a refusal.

Why it exists: the organisation must be able to check that the chat answers only from approved documents and never leaks confidential incident information.

LangGraph: not involved.
ML: not involved.
RAG: not involved.
Rules in code: applies the 25-row default and 200-row maximum.
Database: the main source (chat_turns for all users).
Access: DPO and Security Analyst only. Communications gets 403, because it is an audit area.
/chat/turns vs /audit/chat-turns
	GET /chat/turns	GET /audit/chat-turns
Whose chats	Only yours	Everyone's
Who can use it	All three roles	DPO and Analyst
Area	chat	audit
Purpose	See your own conversation	Oversight and checking


10. POST /auth/signin — Sign In

What it is: the authentication endpoint of BreachWatch AI. It checks whether the username and password belong to a valid seeded account. If the credentials are correct, the endpoint creates a new session and gives the user a token. That token identifies the signed-in user on later API requests.

What it does: the user sends a username and password. The service finds the account, takes that account's stored salt, hashes the supplied password using PBKDF2-HMAC-SHA256 with 200,000 rounds, and compares the result with the stored password hash. If authentication succeeds, the API returns a fresh session token along with information such as the user's role and allowed pages. If authentication fails, the API returns 401 with the same message whether the username or password was wrong.

Why it exists: every protected capability in BreachWatch needs to know who is making the request. The session created here is later used for authorization, so the service can decide whether that person may access the queue, assessment, decision, audit, or chat areas.

LangGraph: not involved.
ML: not involved.
RAG: not involved.
Password security: the main component. password_security.py creates the PBKDF2 hash using the user's password and that account's 16-byte salt.
Rules in code: PBKDF2 uses SHA-256 and 200,000 rounds. If the username does not exist, the route still hashes a random password so that an invalid username and invalid password take roughly similar work. Both cases use the same Username or password is not correct message.
Database: user_accounts is the main source. It stores the username, role, salt and password hash. The plain password is not stored there.
Session: successful authentication produces a random 24-byte session token. Later requests send it using the X-Session-Token header.
Access: this endpoint itself must be reachable before authentication, because a user cannot already have a session token before signing in.
Failure: invalid credentials → 401 Unauthorized.



11. POST /auth/signout — Sign Out

What it is: the endpoint that ends an authenticated user's active BreachWatch session. It is more than simply closing the browser or hiding the dashboard. It invalidates the session on the backend, so that the old token can no longer be used to access protected APIs.

What it does: the request sends the current X-Session-Token. The backend identifies the active session associated with that token and removes or invalidates it. After that, if somebody tries to reuse the same token for /queue, /assessments, /chat/ask, or another protected endpoint, the service should treat the token as invalid and return 401 Sign in first.

Why it exists: session tokens are credentials too. If logout only removed the token from the browser but left it active on the server, somebody who had copied that token could continue calling the API. Server-side sign-out makes the old session unusable.

LangGraph: not involved.
ML: not involved.
RAG: not involved.
Password security: the password is not checked again. Authentication already happened during sign-in.
Rules in code: reads the session token and invalidates the associated session.
Database: the user account itself is not deleted or modified merely because the user signs out. Sign-out is about ending the active session.
Session: this is the main component. The current X-Session-Token becomes unusable.
Access: the user needs an active/known session to meaningfully sign out.
After sign-out: using the old token on protected endpoints → 401.


========================================================================
chat folder 
The chat/ folder has three files, and each does one job:

conversation_memory.py remembers the user's last few chat turns.
response_assistant.py finds answers in the company PDFs, using exactly one Gemini call.
incident_status_answer.py answers questions about a named incident straight from the database, based on the asker's role. It makes no AI call.
============================================================================
conversation_memory.py:
========================================================================

The chat's short-term memory. It reads the user's own last few questions and answers so the assistant can understand follow-ups like "and what about the EU?".
conversation_memory reads the user's last three turns from the database, never from the request, and returns them both as history for the prompt and as extra search words, so follow-up questions work."
username (from the session) + new question
        ↓
Read last 3 turns of THIS user from chat_turns
        ↓
Put them oldest → newest
        ↓
 ┌──────────────────────────┬────────────────────────────────┐
 │ history_text             │ search_text                    │
 │ "Asked: … Answered: …"   │ old questions + new question   │
 │ (or "first question")    │                                │
 └──────────────────────────┴────────────────────────────────┘
        ↓
Returned to routes.py → passed to response_assistant.py
=============================================
response_assistant.py
=====================================
The main brain of the chat. It searches the company documents, asks Gemini once to classify the question and write the answer, and then decides whether that answer is safe to give.


The response assistant searches the approved documents twice, merges the passages, and makes exactly one Gemini call to classify and answer. The code then enforces two safety rules: any question naming an incident is forced to the incident-status path, and an answer is only given if the closest passage is within the 0.6 relevance limit. Otherwise it refuses."
=============================================
incident_status_answer.py
============================================
The part that answers "What is happening with INC-WAW-0042150?". The docstring says no language model is called here. Every word comes from the database record or from config messages.

"Incident status is answered from the database, never by the AI. Analysts and the DPO get a factual summary of the latest assessment. The Communications Agent gets the same refusal for a hidden, undisclosed or non-existent incident, so nothing can be learned from the reply, and after disclosure gets only the published customer notice."

User asks a question (token in X-Session-Token)
        ↓
routes.py: guard → chat area → allowed for all 3 roles
        ↓
① conversation_memory.recall_conversation
   → history_text + search_text (last 3 turns of this user)
        ↓
② response_assistant.answer_from_documents
   → 2 searches (casebook excluded) → ONE Gemini call
   → type checked, incident reference forced, 0.6 relevance check
        ↓
routes.py: save the Gemini call in llm_calls as "CHAT-{username}"
        ↓
Type = INCIDENT STATUS?
   YES → ③ incident_status_answer.answer_incident_status
         → answer from the database by role (no AI)
   NO  → keep the document answer or the refusal
        ↓
routes.py: save the turn in chat_turns
   (question, type, reference, answer, sources, closest distance, was_refused)
        ↓
Response: question_type, incident_reference, answer, source_documents, was_refused


"conversation_memory gives context, response_assistant gives grounded document answers in one AI call, and incident_status_answer gives safe, role-based incident facts from the database. The code, not the AI, decides what is allowed to be said."

========================================================================
persistance folder 
The persistence/ folder is the project's memory: it's the only part of the code that talks to the database (database/breachwatch.db). It's backend code. Each of its three files has one job:

database.py opens the connection to the database file.
models.py defines the 6 tables.
repository.py contains every save and read operation.

api/routes.py · agentic/ · chat/ · run_database_setup.py
              │   (call repository functions)
              ▼
       repository.py   ← every read and write, returns plain dictionaries
              │   (uses the table classes)
       models.py       ← 6 table definitions
              │   (uses the connection)
       database.py     ← engine + SessionFactory
              ▼
       database/breachwatch.db  (SQLite file)
================================================================================
database.py
==================================================

database.py builds the SQLite engine and a SessionFactory once. check_same_thread is off because FastAPI serves requests on several threads, and expire_on_commit is off so saved records stay readable after the commit."
===============================
models.py
===================
"models.py defines six audit tables: user accounts with salted hashes and the session token, agent runs, assessments, DPO decisions in their own table, every LLM call with its latency, and every chat turn including refusals. Together they let us answer who did what, when and why."

===============
repository.py: every read and write
====================================

"repository.py is the single data-access layer. Every write commits immediately so nothing is lost from the audit trail, and every read returns plain dictionaries. Callers pass the filter, so one function serves several endpoints. The key read, fetch_incident_records, outer-joins the assessment with its run and the DPO decision, so a pending assessment still appears with an empty decision."

persistence/ is the backend's memory. database.py opens the SQLite connection, models.py defines six audit tables, and repository.py is the only code that reads or writes them. Every action is committed immediately, so for any assessment we can show who started it, every AI call, what the AI recommended, and who decided what and why."



======================================================================
RAG 
=====================================================================

RAG numbers: remember these
RAG setting/result	Your value
Company PDFs	16
Sections	126
Stored chunks/passages in your actual run	143
Chunk size	700 characters
Chunk overlap	120 characters
Embedding model	all-MiniLM-L6-v2
Vector DB	ChromaDB
General retrieval Top-K	4
Procedure retrieval	3 passages per procedure
Playbook retrieval	3 passages
Your response: applicable procedures	2
Your response: retrieved procedure passages shown	6 total (3 + 3)

=============================================================
RAG → finds the legal rule
Code → calculates the exact deadline
===================================================
"The knowledge base currently contains 143 chunks from 16 PDFs. General retrieval is configured to return top 4 results. Procedure deadline reading is deliberately narrower and retrieves 3 passages from the specific procedure document, while playbook retrieval also uses 3."

======================================================
ml
========================================================
. Effort ML

Effort model gives 53.31 base hours. Government ID makes it sensitive, so ×1.5 = 79.96 hours.


The main 8 points to explain from this response

If interviewer shows this JSON, talk in this order:

1. Incident facts

P1 incident in Bengaluru, 25 systems, India hosted, 75,900 customers, government IDs and payment tokens involved, encrypted key compromised, exfiltration confirmed.

2. Harm prediction

Harm model gives 0.7325 → HIGH because threshold is 0.60.

3. Attack prediction

NLP classifier predicts ransomware(malware encrypted company files), but agreement is only 50%, so the notes do not fully agree.

4. Procedure applicability

Procedure 02 applies because outage is 606 minutes > 60. Procedure 03 applies because India hosting and 1,950 Indian data subjects.

5. RAG evidence

Procedure-specific RAG retrieves the relevant PDF passages. Procedure 02 says 24h / 72h / 1 month; Procedure 03 says 6h from first alert.

6. Deadline engine

Code starts each clock from the correct field and calculates all deadlines from the fixed snapshot. CERT-In is earliest and is already 62.38 hours overdue.

7. Effort ML

Effort model gives 53.31 base hours. Government ID makes it sensitive, so ×1.5 = 79.96 hours.

8. Final operational result

Earliest deadline is already passed, hours available are -62.88 after the 0.5h filing reserve, so the work cannot fit before the deadline.

==========================
post/run assesment 
========================
4. Why customer_notice_required is false (good interview point)

Harm is HIGH, so an interviewer may ask why customers don't have to be told.

The customer-notice duty is read only from the EU procedure (Procedure 01).
This incident has 0 EU data subjects, so Procedure 01 doesn't apply.
So the system says no customer notice is legally required.

"customer_notice_required is a legal rule, not a risk score. The EU procedure doesn't apply, so there's no required notice, but the DPO can still choose to notify customers because the harm is HIGH."






Requirement already satisfied: watchfiles>=0.20 in /home/coder/.local/lib/python3.11/site-packages (from uvicorn[standard]>=0.18.3->chromadb->-r requirements.txt (line 14)) (1.3.0)

[notice] A new release of pip is available: 26.0.1 -> 26.3
[notice] To update, run: pip install --upgrade pip
coder@ebbaebaccffeafddccbabeedddffbbcfedeac-0:~/project/workspace/Project$ python3 run_database_setup.py
database: database/breachwatch.db
  tables: agent_runs, chat_turns, dpo_decisions, llm_calls, security_incidents, user_accounts
  accounts created: 0, already present: 15
coder@ebbaebaccffeafddccbabeedddffbbcfedeac-0:~/project/workspace/Project$ python3 run_data_pipeline.py
security_incidents_train      30728 received ->  29715 kept  (1013 removed)
security_incidents_eval        8613 received ->   8308 kept  (305 removed)
containment_effort_train      29710 received ->  28611 kept  (1099 removed)
containment_effort_eval        6132 received ->   5913 kept  (219 removed)
analyst_incident_notes        34685 received ->  32405 kept  (2280 removed)

quality report written to output/data_quality_report.json
coder@ebbaebaccffeafddccbabeedddffbbcfedeac-0:~/project/workspace/Project$ python3 run_model_training.py
training three models
  harm    HistGradientBoostingClassifier (native categories)      eval ROC AUC 0.8850  (train 0.9114, gap +0.0264)
  effort  HistGradientBoostingRegressor on log hours (native categories) eval R2 0.7309  MAE 5.01 h  (train 0.7848, gap +0.0539)
  attack  TF-IDF word and character n-grams with LinearSVC        eval macro F1 0.8811  (train 0.9138, gap +0.0328)

metrics written to output/model_metrics.json
every model is above the minimum config sets for it
coder@ebbaebaccffeafddccbabeedddffbbcfedeac-0:~/project/workspace/Project$ python3 run_knowledge_indexing.py
building the incident response knowledge index
Loading weights: 100%|███████████████████████████████████████████████████████████████████████████████████████████████████████████████| 103/103 [00:00<00:00, 6849.31it/s]
Warning: You are sending unauthenticated requests to the HF Hub. Please set a HF_TOKEN to enable higher rate limits and faster downloads.
    documents read:  16
    sections found:  126
    passages stored: 143
    store location:  database/chroma_store

reporting deadlines, read back from each procedure's own document
  Procedure 01   Procedure-01-EU-Personal-Data-Breach.pdf
      notification to the lead supervisory authority     within 72 hours of awareness (confirmed_at)
  Procedure 02   Procedure-02-Significant-Incident-Reporting.pdf
      early warning                                      within 24 hours of awareness (confirmed_at)
      incident notification                              within 72 hours of awareness (confirmed_at)
      final report                                       1 month(s) after the incident notification is filed
  Procedure 03   Procedure-03-India-Cyber-Incident-Reporting.pdf
      incident report to CERT-In                         within 6 hours of the first alert (first_alert_at)

customers need not be told where the data protection state is Encrypted   Procedure-01-EU-Personal-Data-Breach.pdf

every procedure was read from its own document
coder@ebbaebaccffeafddccbabeedddffbbcfedeac-0:~/project/workspace/Project$ python3 run api_service.py
python3: can't open file '/home/coder/project/workspace/Project/run': [Errno 2] No such file or directory
coder@ebbaebaccffeafddccbabeedddffbbcfedeac-0:~/project/workspace/Project$ python3 run_api_service.py
Loading weights: 100%|█████████████████████| 103/103 [00:00<00:00, 7029.64it/s]
Warning: You are sending unauthenticated requests to the HF Hub. Please set a HF_TOKEN to enable higher rate limits and faster downloads.
BreachWatch AI API at http://localhost:8081  (docs: http://localhost:8081/docs)
INFO:     Started server process [7407]


{
  "incident_reference": "INC-BLR-0041951",
  "analyst_request": "Can we complete the required work before the deadline?"
}
  "analyst_request": "What are the most urgent actions for this incident?"
  "analyst_request": "What are the reporting deadlines for this incident?"
 "analyst_request": "Please prepare a complete assessment for the DPO."
  "analyst_request": "do we need to report this"


assessment_plan_text is the Planner Agent's investigation plan. It contains the priority, the checks that should be performed, and why those checks matter. assessment_text is the final consolidated incident assessment written after the harm, attack and reporting analysis. It summarizes the established facts, risk, reporting duties and deadline position




Do we need to notify customers?

What should we do after a ransomware attack?
What should we do after a phishing attack?
How should we preserve evidence?
What information should we collect about an incident?


What should customers do after a phishing attack?
What should customers do if their password is compromised?








turn_id=chat turn mean how many recent chat you want to seee 

turn_id=2/ 25 anything you can put 
turn_limit=20

9a. 
"question": "What should customers do after a phishing attack?"

9b. 
"question": "What happened with INC-WAW-0042150?"


 "decision": "NOTIFY REGULATOR",
  "decision_reason": "India procedure applies and the CERT-In report is overdue."


{ "incident_reference": "INC-WAW-0042150", "analyst_request": "Do we need to report this?" }

"Let me take one incident, INC-WAW-0042150. Priya, a Security Analyst, signs in and gets a session token after a PBKDF2 hash check with constant-time comparison. She opens the ranked queue and the incident detail. No LLM is used there, because the facts come from the three ML models, the deadline rules and the procedure PDFs. She starts an assessment, and LangGraph runs five Gemini agents and pauses at the DPO gate with status PENDING_DECISION. If she tries to decide, the backend returns 403, because only the DPO has the decision area. Ines, the DPO, signs in and chooses NOTIFY REGULATOR. The graph resumes from its checkpoint and writes the regulator filing, so the status becomes NOTIFIED and the call budget shows 6 of 6. Ananya from Communications can use the chat for playbook advice, but she gets a refusal about that incident because customers were never notified. Every chat turn is visible in the audit endpoint. When Priya signs out, her token is cleared in the database, so reusing it returns 401."










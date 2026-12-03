Idea Submission Phase

MODULE CLOSING IN

00d06h48m
Submission Instruction

Teams must use the official template for Idea submissions; download it here

Starting Date

06/11/2026 09:10:00 AM(IST)
Ending Date

03/12/2026 11:59:00 PM(IST)
Challenges
*

Voice-Powered Enterprise Knowledge & Decision Agent
What is your Idea about? (Explain your solution)
*

Anuvach.AI (Anuvaad, translation + Kavach, shield) is a multilingual voice companion that democratises company security policy: the right guidance for every stakeholder, when they need it most. A suspicious call, phishing message or lost device can leave anyone unsure what to do. Employees tell Anuvach what happened in any of nine languages, without diagnosing the risk. Gemini 3.8 Live supports natural, interruptible dialogue. Anuvach offers calm next steps and names the policy it used. If a report is needed, it drafts one. With consent, Android app and permission observations add context, kept separate from the person's account. The employee reviews, edits and confirms before anything is sent, then follows progress in the app. Security teams see an auditable case, review the suggested severity and record decisions. Policy owners choose which documents ground the answers. Next: Gemini drafts policies and finds gaps, with human approval. Anuvach turns uncertainty into a timely, human-led response.

1011/1024

What problem are you trying to solve?
*

A security incident may start with a suspicious call, lost device or exposed customer file. Attackers can win trust using local languages and workplace cues. No one should need to translate a worrying moment into a formal English ticket before getting help. Yet policy often sits in long documents, far from that moment. The gap matters: 60% of breaches involved a human element and 30% a third party (Verizon DBIR 2025). 69% of employees had bypassed security guidance in the past 12 months (Gartner, 2022). India has 22 constitutionally scheduled languages. CERT-In requires specified incidents to be reported within 6 hours of noticing them. The DPDP Rules 2025 add personal-data-breach duties. Employees guess, fear blame or stay silent. Security teams chase facts from vague emails. Policy owners cannot easily see which questions go unanswered. Response time is lost between first doubt and an actionable, policy-grounded report. We aim to close that gap for the people policy is written for.

998/1024

Technology Stack being used
*

Voice: Gemini 3.8 Live, speech to speech. Reasoning: Gemini 3.5 Flash-Lite for chat, triage and the Security Desk agent. Agents: Google Agent Development Kit (ADK), with A2A between the employee and triage agents. Gemini Enterprise: the Security Desk agent runs on Agent Runtime in Gemini Enterprise Agent Platform. It has six read-only tools and is connected to our incidents and policies. An MCP server is built and tested locally; connecting it to the Gemini Enterprise app is next. Grounding: Gemini embeddings with AlloyDB and pgvector. Data and identity: Firestore, Firebase Authentication. Backend: Fastify (TypeScript) API and Python agents on Cloud Run, deployed by Cloud Build. Interfaces: Flutter app for employees; React console on Firebase Hosting. The apps never call Gemini or a database directly. The API checks identity on employee and administrator requests and records an audit trail. Console: https://anuvachai.web.app (sign-in required). Code: https://github.com/abhnovice/AnuvachAI

1003/1024

Impact of your solution
*

Anuvach turns the first uncertain moment into a confirmed, policy-grounded case with ownership and evidence. Employees get clear guidance in time to act, security teams aim for less rework and a clearer audit trail, and policy owners publish once for every team. Human reviewers retain control. The stakes are real: IBM's 2026 India study found phishing, including voice and SMS, was the top initial vector (19%), with an average breach cost of Rs 25.5 crore. These are industry costs, not savings we claim. Evidence so far: in a computer-generated speech test, Gemini Live began replying in 1.33 to 1.64 seconds across nine languages. Pilot target: 50% lower median report-to-triage time with 100 users. Estimated AI cost: about Rs 1 per 45-second voice question, before history and hosting. Market ceiling: 7.98 crore EPFO contributing members at an illustrative Rs 600 per seat a year implies about Rs 4,788 crore. Over time, cases can guide awareness training and policy updates, and the design can extend to vendors.

1021/1024

Upload your Idea Submission Deck
*

AnuvachAI-Idea-Submission.pdf
Drop your pdf here or browse
Supports: pdf file upto 5 MB.


Should this attempt of your submission taken forward for evaluation?
*

Yes

Not this one
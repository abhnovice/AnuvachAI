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

Anuvach.AI (Anuvaad, translation + Kavach, shield) is a multilingual voice companion that democratises company security policy, above all for gig and blue-collar workers. As India moves into faster, tech-led work, every worker deserves protection in their own language. A suspicious call, phishing message or lost device can leave anyone unsure what to do. A delivery rider or cleaner can tell Anuvach what happened in any of nine languages, without diagnosing the risk. Gemini 3.8 Live supports natural, interruptible dialogue. Anuvach offers calm next steps and names the policy it used. If a report is needed, it drafts one. With consent, Android app and permission observations add context, kept separate from the person's account. The worker reviews, edits and confirms before anything is sent. Security teams see an auditable case, review the suggested severity and record decisions. Policy owners choose which documents ground the answers. Next: Gemini drafts policies and finds gaps, with human approval.

1012/1024

What problem are you trying to solve?
*

India's workplaces are going digital fast, and gig and blue-collar workers now handle apps, OTPs and customer data. NITI Aayog projects 2.35 crore gig workers by 2029-30. Yet policy often sits in long documents written for desks. A rider may get a suspicious call, a sample collector may lose a phone holding customer details. Attackers can win trust using local languages. No one should need to write a formal English ticket before getting help. The gap matters: 60% of breaches involved a human element and 30% a third party (Verizon DBIR 2025). 69% of employees had bypassed security guidance in the past 12 months (Gartner, 2022). India has 22 constitutionally scheduled languages. CERT-In requires specified incidents to be reported within 6 hours of noticing them. The DPDP Rules 2025 add personal-data-breach duties. Workers guess, fear blame or stay silent. Security teams chase facts from vague emails. Policy owners cannot easily see unanswered questions. We aim to bridge that gap for every worker.

1009/1024

Technology Stack being used
*

Voice: Gemini 3.8 Live, speech to speech. Reasoning: Gemini 3.5 Flash-Lite for chat, triage and the Security Desk agent. Agents: Google Agent Development Kit (ADK), with A2A between the employee and triage agents. Gemini Enterprise: the Security Desk agent runs on Agent Runtime in Gemini Enterprise Agent Platform. It has six read-only tools and is connected to our incidents and policies. An MCP server is built and tested locally; connecting it to the Gemini Enterprise app is next. Grounding: Gemini embeddings with AlloyDB and pgvector. Data and identity: Firestore, Firebase Authentication. Backend: Fastify (TypeScript) API and Python agents on Cloud Run, deployed by Cloud Build. Interfaces: Flutter app for workers; React console on Firebase Hosting. The apps never call Gemini or a database directly. The API checks identity on employee and administrator requests and records an audit trail. Console: https://anuvachai.web.app (sign-in required). Code: https://github.com/abhnovice/AnuvachAI

1001/1024

Impact of your solution
*

Anuvach aims to bridge the gap between India's fast-moving tech economy and the gig and blue-collar workers it relies on. They get clear guidance in time to act, security teams aim for less rework and a clearer audit trail, and policy owners publish once for every worker. Human reviewers retain control. IBM's 2026 India study found phishing, including voice and SMS, was the top initial vector (19%), with an average breach cost of Rs 25.5 crore. These are industry costs, not savings we claim. Evidence so far: in a computer-generated speech test, Gemini Live began replying in 1.33 to 1.64 seconds across nine languages. Pilot target: more than 50% lower median report-to-triage time with 100 users. Estimated AI cost: about Rs 1 per 45-second voice question, before history and hosting. Market ceiling: 7.98 crore EPFO contributing members at an illustrative Rs 600 per seat a year implies about Rs 4,788 crore. Gig workers are a further opportunity. Over time, cases can guide training and policy updates.

1011/1024

Upload your Idea Submission Deck
*

AnuvachAI-Idea-Submission.pdf
Drop your pdf here or browse
Supports: pdf file upto 5 MB.


Should this attempt of your submission taken forward for evaluation?
*

Yes

Not this one
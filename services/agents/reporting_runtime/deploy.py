"""Deploy or update the employee reporting agent on Agent Runtime.

Run from services/agents with the Agent Platform SDK installed:
    python -m reporting_runtime.deploy --project PROJECT [--engine ID]

KNOWLEDGE_URL is read from the environment and passed through without printing it.
"""

from __future__ import annotations

import argparse
import os

import agentplatform
from agentplatform._genai import _runtimes_utils

from reporting_runtime.agent import build_runtime


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project", required=True)
    parser.add_argument("--region", default="us-central1")
    parser.add_argument("--engine", help="Existing reasoning engine ID to update")
    parser.add_argument("--service-account", default=None)
    parser.add_argument("--staging-bucket", default=None)
    args = parser.parse_args()

    app = build_runtime()
    methods = [
        _runtimes_utils._to_dict(spec)
        for spec in _runtimes_utils._generate_class_methods_spec_or_raise(
            agent=app, operations=app.register_operations()
        )
    ]
    config = {
        "display_name": "Anuvach Employee Reporting",
        "description": (
            "Listens to employees and gig workers describe suspicious calls, messages and "
            "requests in their own language, answers policy questions with citations, "
            "and prepares an editable incident report. Voice runs on Gemini 3.8 Live."
        ),
        # Live voice needs the EXPERIMENTAL server, which loads a pickled agent object.
        "staging_bucket": args.staging_bucket or f"gs://{args.project}-agent-staging",
        "extra_packages": ["anuvach_agents", "security_desk", "reporting_runtime"],
        "requirements": [
            line.strip()
            for line in open("reporting_runtime/requirements.txt", encoding="utf-8")
            if line.strip()
        ] + ["cloudpickle>=3,<4"],
        "class_methods": methods,
        "agent_server_mode": "EXPERIMENTAL",
        "env_vars": {
            "REPORTING_LIVE_MODEL": "gemini-3.8-live",
            "REPORTING_TEXT_MODEL": "gemini-3.8-flash",
            "KNOWLEDGE_URL": os.environ["KNOWLEDGE_URL"],
        },
        "service_account": args.service_account
        or f"security-desk@{args.project}.iam.gserviceaccount.com",
    }
    client = agentplatform.Client(project=args.project, location=args.region)
    if args.engine:
        name = f"projects/{args.project}/locations/{args.region}/reasoningEngines/{args.engine}"
        result = client.runtimes.update(name=name, agent=app, config=config)
    else:
        result = client.runtimes.create(agent=app, config=config)
    print(result.api_resource.name)


if __name__ == "__main__":
    main()

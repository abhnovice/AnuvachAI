# MCP server for Gemini Enterprise Business edition. Build context: a folder holding
# security_desk/ and Grounding_Sources/ (the five policy templates).
FROM python:3.12-slim
WORKDIR /app
COPY security_desk/requirements-mcp.txt .
RUN pip install --no-cache-dir -r requirements-mcp.txt
COPY security_desk security_desk
COPY Grounding_Sources Grounding_Sources
USER nobody
CMD ["python", "-m", "security_desk.mcp_server"]

import ballerinax/github;
import ballerinax/openai.chat;

// Fetches open issues from the configured GitHub repository
function fetchGithubIssues() returns github:Issue[]|error {
    github:IssuesListForRepoQueries issueQueries = {
        state: "open",
        perPage: 50
    };
    github:Issue[] issues = check githubClient->/repos/[githubOwner]/[githubRepo]/issues(queries = issueQueries);
    return issues;
}

// Builds a prompt string from the list of GitHub issues
function buildIssuePrompt(github:Issue[] issues) returns string {
    string issueList = "";
    foreach github:Issue issue in issues {
        string? rawBody = issue?.body;
        string issueBody = rawBody ?: "No description";
        issueList = issueList + string `#${issue.number}: ${issue.title}
State: ${issue.state}
Description: ${issueBody}

`;
    }
    return string `You are a helpful assistant. Summarize the following GitHub issues from the repository "${githubOwner}/${githubRepo}" into a concise paragraph. Highlight key themes, common problems, and any critical issues.

Issues:
${issueList}`;
}

// Calls OpenAI to summarize the GitHub issues
function summarizeIssues(github:Issue[] issues) returns string|error {
    string promptText = buildIssuePrompt(issues);
    chat:CreateChatCompletionRequest chatRequest = {
        model: "gpt-4o-mini",
        messages: [
            {
                role: "user",
                content: promptText
            }
        ]
    };
    chat:CreateChatCompletionResponse chatResponse = check openAiClient->/chat/completions.post(chatRequest);
    chat:CreateChatCompletionResponse_choices[] choices = chatResponse.choices;
    if choices.length() == 0 {
        return error("No response from OpenAI");
    }
    chat:CreateChatCompletionResponse_choices firstChoice = choices[0];
    chat:ChatCompletionResponseMessage responseMessage = firstChoice.message;
    string? summaryContent = responseMessage.content;
    if summaryContent is () {
        return error("Empty content in OpenAI response");
    }
    return summaryContent;
}

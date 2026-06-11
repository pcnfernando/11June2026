import ballerina/io;
import ballerina/time;
import ballerinax/github;
import ballerinax/googleapis.sheets;

public function main() returns error? {
    // Fetch GitHub issues
    io:println("Fetching GitHub issues from ", githubOwner, "/", githubRepo, "...");
    github:Issue[] issues = check fetchGithubIssues();
    io:println("Fetched ", issues.length(), " open issues.");

    if issues.length() == 0 {
        io:println("No open issues found. Exiting.");
        return;
    }

    // Summarize issues using OpenAI
    io:println("Summarizing issues using OpenAI...");
    string summary = check summarizeIssues(issues);
    io:println("Summary generated successfully.");

    // Build timestamp
    time:Civil currentTime = time:utcToCivil(time:utcNow());
    string timestamp = string `${currentTime.year}-${currentTime.month}-${currentTime.day} ${currentTime.hour}:${currentTime.minute}`;

    // Append summary row to Google Sheet
    io:println("Posting summary to Google Sheets...");
    sheets:A1Range targetRange = {
        sheetName: sheetName
    };
    _ = check sheetsClient->appendValue(
        spreadsheetId,
        [timestamp, githubOwner + "/" + githubRepo, issues.length(), summary],
        targetRange
    );
    io:println("Summary successfully posted to Google Sheets.");
}

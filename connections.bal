import ballerinax/github;
import ballerinax/googleapis.sheets;
import ballerinax/openai.chat;

// GitHub client
final github:Client githubClient = check new ({
    auth: {token: githubToken}
});

// OpenAI chat client
final chat:Client openAiClient = check new ({
    auth: {token: openAiToken}
});

// Google Sheets client
final sheets:Client sheetsClient = check new ({
    auth: {
        refreshToken: sheetsRefreshToken,
        clientId: sheetsClientId,
        clientSecret: sheetsClientSecret
    }
});

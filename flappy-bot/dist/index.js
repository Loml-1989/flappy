import "dotenv/config";
const SCORES_URL = "https://advant-sendmesmthing-default-rtdb.asia-southeast1.firebasedatabase.app/scores.json";
const lastScores = {};
let firstCheck = true;
async function checkScores() {
    try {
        const res = await fetch(SCORES_URL);
        if (!res.ok)
            throw new Error(`Firebase returned ${res.status}`);
        const scores = (await res.json());
        for (const [slackId, score] of Object.entries(scores ?? {})) {
            if (!/^[UW][A-Z0-9]+$/.test(slackId) || score <= (lastScores[slackId] ?? 0))
                continue;
            if (!firstCheck) {
                const slackRes = await fetch("https://slack.com/api/chat.postMessage", {
                    method: "POST",
                    headers: {
                        Authorization: `Bearer ${process.env.SLACK_BOT_TOKEN}`,
                        "Content-Type": "application/json",
                    },
                    body: JSON.stringify({
                        channel: slackId,
                        text: `New Flappy Bird high score: ${Number(score)}! :birbpop: `,
                    }),
                });
                const data = (await slackRes.json());
                if (!data.ok)
                    throw new Error(`Slack error: ${data.error ?? slackRes.status}`);
            }
            lastScores[slackId] = score;
        }
        firstCheck = false;
    }
    catch (error) {
        console.error(error);
    }
}
console.log("Your Slack bot is running!");
await checkScores();
setInterval(checkScores, 15_000);
//# sourceMappingURL=index.js.map
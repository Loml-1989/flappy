import { App } from "@slack/bolt";
import { config } from "dotenv";

config();

const app = new App({
    token: process.env.SLACK_BOT_TOKEN!,
    signingSecret: process.env.SLACK_SIGNING_SECRET!,
});

const SCORES_URL = "https://advant-sendmesmthing-default-rtdb.asia-southeast1.firebasedatabase.app/scores.json";
const lastScores: Record<string, number> = {};
let firstCheck = true;

async function checkScores(): Promise<void> {
    try {
        const res = await fetch(SCORES_URL);
        if (!res.ok) throw new Error(`Firebase returned ${res.status}`);
        const scores = (await res.json()) as Record<string, number> | null;

        for (const [slackId, score] of Object.entries(scores ?? {})) {
            if (!/^[UW][A-Z0-9]+$/.test(slackId) || score <= (lastScores[slackId] ?? 0)) continue;
            lastScores[slackId] = score;

            if (!firstCheck) {
                await app.client.chat.postMessage({
                    channel: slackId,
                    text: `New Flappy Bird high score: ${Number(score)}! :birbpop: `,
                });
            }
        }
        firstCheck = false;
    } catch (error) {
        console.error(error);
    }
}

(async () => {
    await app.start(process.env.PORT || 3001);
    console.log("Your Slack bot is running!");
    await checkScores();
    setInterval(checkScores, 15_000);
})();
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
            const isValidId = /^[UW][A-Z0-9]+$/.test(slackId);
            if (!isValidId) {
                continue;
            }

            if (typeof score !== "number") {
                continue;
            }

            const oldScore = lastScores[slackId] ?? 0;
            if (score <= oldScore) {
                continue;
            }

            lastScores[slackId] = score;

            if (!firstCheck) {
                let message = "U are noob, but hey! it's a start!";
                if (score >= 20) {
                    message = "AWESOME!!";
                } else if (score >= 10) {
                    message = "GETTING BETTER HUH?";
                } else if (score >= 5) {
                    message = "GOOODBOYY!";
                } else if (score >= 3) {
                    message = "LOOOL!";
                }

                await app.client.chat.postMessage({
                    channel: slackId,
                    text: `New Flappy Bird high score: ${score}! :birbpop: ${message}`,
                });
            }
        }
        firstCheck = false;
    } catch (error) {
        console.error(error);
    }
}

async function startBot(): Promise<void> {
    await app.start(process.env.PORT || 3001);
    console.log("Your Slack bot is running!");
    await checkScores();
    setInterval(checkScores, 15_000);
}

startBot();
export const openapiDocument = {
  openapi: "3.0.0",
  info: {
    title: "MoMo Credit Mini-App API",
    version: "2.0.0",
    description: "API Documentation for the Gamified MoMo Credit Mini-App."
  },
  servers: [
    { url: "https://momo-credit.pasekamabitsela22.workers.dev", description: "Production" },
    { url: "http://localhost:8787", description: "Local Development" }
  ],
  paths: {
    "/v1/auth/momo-sso": {
      post: {
        summary: "Mini-App SSO Login",
        tags: ["Authentication"],
        requestBody: {
          content: {
            "application/json": {
              schema: {
                type: "object",
                properties: {
                  momo_mini_app_token: { type: "string" },
                  phone_number: { type: "string" }
                }
              }
            }
          }
        },
        responses: { "200": { description: "Successful login" } }
      }
    },
    "/v1/users/{userId}/gamification/login": {
      post: {
        summary: "Claim Daily Login XP",
        tags: ["Gamification"],
        parameters: [{ name: "userId", in: "path", required: true, schema: { type: "string" } }],
        responses: { "200": { description: "XP Awarded" } }
      }
    },
    "/v1/users/{userId}/ai-coach": {
      get: {
        summary: "Gemini AI Coach",
        tags: ["AI & Insights"],
        parameters: [{ name: "userId", in: "path", required: true, schema: { type: "string" } }],
        responses: { "200": { description: "AI Coaching feedback and level-up tips" } }
      }
    },
    "/v1/loans/apply": {
      post: {
        summary: "Apply for Loan",
        tags: ["Loans"],
        requestBody: {
          content: {
            "application/json": {
              schema: {
                type: "object",
                properties: {
                  user_id: { type: "string" },
                  amount: { type: "number" }
                }
              }
            }
          }
        },
        responses: { "201": { description: "Loan approved and disbursed" } }
      }
    },
    "/v1/loans/{loanId}/repay": {
      post: {
        summary: "Micro-Repayment",
        tags: ["Loans"],
        parameters: [{ name: "loanId", in: "path", required: true, schema: { type: "string" } }],
        requestBody: {
          content: {
            "application/json": {
              schema: {
                type: "object",
                properties: { amount: { type: "number" } }
              }
            }
          }
        },
        responses: { "200": { description: "Repayment triggered via MoMo" } }
      }
    },
    "/v1/loans/{loanId}/statement": {
      get: {
        summary: "Download Loan Statement",
        tags: ["Documents & Compliance"],
        parameters: [{ name: "loanId", in: "path", required: true, schema: { type: "string" } }],
        responses: { "200": { description: "HTML Statement returned" } }
      }
    },
    "/v1/support/disputes/{userId}": {
      post: {
        summary: "Submit Payment Dispute",
        tags: ["Support"],
        parameters: [{ name: "userId", in: "path", required: true, schema: { type: "string" } }],
        requestBody: {
          content: {
            "application/json": {
              schema: {
                type: "object",
                properties: {
                  loan_id: { type: "string" },
                  reason: { type: "string", example: "payment_not_reflected" },
                  description: { type: "string" }
                }
              }
            }
          }
        },
        responses: { "201": { description: "Dispute submitted" } }
      }
    }
  }
};

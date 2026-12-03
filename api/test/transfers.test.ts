import request from "supertest";
import { ApiError } from "../src/types";
import { buildApp, TOKEN_ANA, TOKEN_LUIS } from "./helpers";

const bearer = (t: string) => ({ Authorization: `Bearer ${t}` });
const valid = { fromAccountNumber: "1000001111", toAccountNumber: "9000009999", amount: 150.5, note: "renta", operationId: "op-1234567890abcdef" };

describe("POST /transfers", () => {
  it("transferencia válida: 201 y reenvía el JWT al servicio Python", async () => {
    const { app, transfers } = buildApp();
    const res = await request(app).post("/transfers").set(bearer(TOKEN_ANA)).send(valid);
    expect(res.status).toBe(201);
    expect(res.body).toEqual({ ok: true, newBalance: 840, reference: "ref1", fee: 0 });
    expect(transfers.calls).toHaveLength(1);
    expect(transfers.calls[0]?.user.token).toBe(TOKEN_ANA);
    expect(transfers.calls[0]?.input).toEqual(valid);
  });

  it("no se puede transferir desde una cuenta ajena (403)", async () => {
    const { app, transfers } = buildApp();
    const res = await request(app).post("/transfers").set(bearer(TOKEN_LUIS)).send(valid);
    expect(res.status).toBe(403);
    expect(res.body.error.reason).toBe("not_owner");
    expect(transfers.calls).toHaveLength(0);
  });

  it.each([
    [{ ...valid, amount: 0 }, "invalid_amount"],
    [{ ...valid, amount: -5 }, "invalid_amount"],
    [{ ...valid, amount: "10" }, "invalid_amount"],
    [{ ...valid, amount: 10.123 }, "amount_decimals"],
    [{ ...valid, toAccountNumber: "12" }, "invalid_destination"],
    [{ ...valid, fromAccountNumber: "abc" }, "invalid_source"],
    [{ ...valid, toAccountNumber: valid.fromAccountNumber }, "same_account"],
    [{ ...valid, note: "x".repeat(101) }, "invalid_note"],
    [{ ...valid, operationId: "corto" }, "invalid_operation_id"],
  ])("cuerpo inválido responde 400 (%#)", async (body, reason) => {
    const { app, transfers } = buildApp();
    const res = await request(app).post("/transfers").set(bearer(TOKEN_ANA)).send(body);
    expect(res.status).toBe(400);
    expect(res.body.error.reason).toBe(reason);
    expect(transfers.calls).toHaveLength(0);
  });

  it("propaga el error de negocio del servicio Python (saldo insuficiente)", async () => {
    const { app, transfers } = buildApp();
    transfers.failWith = new ApiError(400, "Saldo insuficiente.", "insufficient_funds");
    const res = await request(app).post("/transfers").set(bearer(TOKEN_ANA)).send(valid);
    expect(res.status).toBe(400);
    expect(res.body.error).toEqual({ message: "Saldo insuficiente.", reason: "insufficient_funds" });
  });

  it("JSON malformado responde 400", async () => {
    const { app } = buildApp();
    const res = await request(app)
      .post("/transfers")
      .set(bearer(TOKEN_ANA))
      .set("Content-Type", "application/json")
      .send("{no es json");
    expect(res.status).toBe(400);
    expect(res.body.error.reason).toBe("invalid_json");
  });

  it("ruta inexistente responde 404", async () => {
    const { app } = buildApp();
    const res = await request(app).get("/nada");
    expect(res.status).toBe(404);
  });
});

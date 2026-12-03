import request from "supertest";
import { ANA_ACCOUNTS, buildApp, TOKEN_ANA, TOKEN_LUIS } from "./helpers";

const bearer = (t: string) => ({ Authorization: `Bearer ${t}` });

describe("GET /accounts", () => {
  it("devuelve solo las cuentas del usuario autenticado", async () => {
    const { app } = buildApp();
    const res = await request(app).get("/accounts").set(bearer(TOKEN_ANA));
    expect(res.status).toBe(200);
    expect(res.body.items).toEqual(ANA_ACCOUNTS);
  });

  it("otro usuario no ve las cuentas de Ana", async () => {
    const { app } = buildApp();
    const res = await request(app).get("/accounts").set(bearer(TOKEN_LUIS));
    expect(res.body.items).toEqual([]);
  });
});

describe("GET /accounts/:number/movements", () => {
  it("devuelve movimientos de una cuenta propia con límite y cursor", async () => {
    const { app, data } = buildApp();
    const res = await request(app)
      .get("/accounts/1000001111/movements?limit=5&cursor=2026-12-01T11:00:00.000000")
      .set(bearer(TOKEN_ANA));
    expect(res.status).toBe(200);
    expect(res.body.items).toHaveLength(1);
    expect(data.movementCalls).toEqual([
      ["uid-ana", "1000001111", 5, "2026-12-01T11:00:00.000000"],
    ]);
  });

  it("usa el límite por defecto (10)", async () => {
    const { app, data } = buildApp();
    await request(app).get("/accounts/1000001111/movements").set(bearer(TOKEN_ANA));
    expect(data.movementCalls[0]?.[2]).toBe(10);
  });

  it("una cuenta ajena responde 404 y no consulta movimientos", async () => {
    const { app, data } = buildApp();
    const res = await request(app).get("/accounts/1000001111/movements").set(bearer(TOKEN_LUIS));
    expect(res.status).toBe(404);
    expect(data.movementCalls).toHaveLength(0);
  });

  it.each([
    ["/accounts/abc/movements", "invalid_account"],
    ["/accounts/1000001111/movements?limit=0", "invalid_limit"],
    ["/accounts/1000001111/movements?limit=500", "invalid_limit"],
    ["/accounts/1000001111/movements?cursor=;drop", "invalid_cursor"],
  ])("%s responde 400", async (path, reason) => {
    const { app } = buildApp();
    const res = await request(app).get(path).set(bearer(TOKEN_ANA));
    expect(res.status).toBe(400);
    expect(res.body.error.reason).toBe(reason);
  });
});

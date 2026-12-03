import { CloudFunctionTransferGateway, functionsUrl } from "../src/gateways";

const user = { uid: "uid-ana", token: "jwt-de-ana" };
const input = { fromAccountNumber: "1000001111", toAccountNumber: "9000009999", amount: 10 };

function fakeFetch(status: number, body: unknown) {
  const calls: Array<{ url: string; init: RequestInit }> = [];
  const fetcher = (async (url: string, init: RequestInit) => {
    calls.push({ url, init });
    return new Response(JSON.stringify(body), { status });
  }) as unknown as typeof fetch;
  return { fetcher, calls };
}

describe("CloudFunctionTransferGateway", () => {
  it("usa el protocolo callable y reenvía el JWT", async () => {
    const { fetcher, calls } = fakeFetch(200, { result: { ok: true, newBalance: 90, reference: "r", fee: 0 } });
    const result = await new CloudFunctionTransferGateway("http://x/f", fetcher).transfer(user, input);
    expect(result.newBalance).toBe(90);
    expect(calls[0]?.url).toBe("http://x/f");
    expect((calls[0]?.init.headers as Record<string, string>).authorization).toBe("Bearer jwt-de-ana");
    expect(JSON.parse(String(calls[0]?.init.body))).toEqual({ data: input });
  });

  it.each([
    ["UNAUTHENTICATED", 401],
    ["PERMISSION_DENIED", 403],
    ["NOT_FOUND", 404],
    ["INVALID_ARGUMENT", 400],
    ["FAILED_PRECONDITION", 400],
    ["ALREADY_EXISTS", 409],
    ["INTERNAL", 502],
  ])("traduce %s a HTTP %i", async (status, http) => {
    const { fetcher } = fakeFetch(400, { error: { status, message: "m", details: { reason: "r" } } });
    await expect(new CloudFunctionTransferGateway("http://x/f", fetcher).transfer(user, input)).rejects.toMatchObject({
      status: http,
      reason: "r",
    });
  });

  it("si el servicio no responde, devuelve 502", async () => {
    const fetcher = (async () => {
      throw new Error("ECONNREFUSED");
    }) as unknown as typeof fetch;
    await expect(new CloudFunctionTransferGateway("http://x/f", fetcher).transfer(user, input)).rejects.toMatchObject({
      status: 502,
    });
  });
});

describe("functionsUrl", () => {
  it("emulador", () => {
    expect(functionsUrl({ FUNCTIONS_BASE_URL: "http://127.0.0.1:5001/", GCLOUD_PROJECT: "bankpick-dev" })).toBe(
      "http://127.0.0.1:5001/bankpick-dev/us-central1/transfer_funds",
    );
  });
  it("producción", () => {
    expect(functionsUrl({ GCLOUD_PROJECT: "p", FUNCTIONS_REGION: "us-east1" })).toBe(
      "https://us-east1-p.cloudfunctions.net/transfer_funds",
    );
  });
});

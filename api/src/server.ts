import {
  CloudFunctionTransferGateway,
  FirebaseTokenVerifier,
  FirestoreBankData,
  functionsUrl,
} from "./gateways";
import { createApp } from "./app";

const port = Number(process.env.PORT ?? 3000);

const app = createApp({
  verifier: new FirebaseTokenVerifier(),
  data: new FirestoreBankData(),
  transfers: new CloudFunctionTransferGateway(functionsUrl()),
});

app.listen(port, () => {
  console.log(`API de BankPick escuchando en http://localhost:${port}`);
});

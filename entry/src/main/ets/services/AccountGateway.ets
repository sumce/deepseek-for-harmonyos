import { WebUser } from '../chat/WebModels';

// The authentication boundary. No captured credential, API key, device imitation
// or browser storage is accepted by the native UI. A verified Web-account
// authorization implementation must supply this interface in a future revision.
export interface AccountGateway {
  isAvailable(): boolean;
  currentUser(): Promise<WebUser>;
  signOut(): Promise<void>;
}

export class PendingAccountGateway implements AccountGateway {
  isAvailable(): boolean {
    return false;
  }

  async currentUser(): Promise<WebUser> {
    throw new Error('Web 账户认证尚未完成联调');
  }

  async signOut(): Promise<void> {
    throw new Error('当前没有已登录的 Web 账户');
  }
}

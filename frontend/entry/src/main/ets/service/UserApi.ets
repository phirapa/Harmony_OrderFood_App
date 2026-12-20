import { HttpClient } from '../common/HttpClient';
import { UserInfo } from '../model/Dto';

interface LoginPayload {
  phone: string;
  password: string;
}

interface RegisterPayload {
  phone: string;
  password: string;
}

// 用户相关接口
export class UserApi {
  private static cleanPhone(phone: string): string {
    return phone.replace(/\s+/g, '');
  }

  // 登录：手机号不存在时后端会返回“用户不存在，请先注册”
  static login(phone: string, password: string): Promise<UserInfo> {
    const payload: LoginPayload = {
      phone: UserApi.cleanPhone(phone),
      password: password
    };
    return HttpClient.post<UserInfo>('/user/login', payload);
  }

  // 注册新账号
  static register(phone: string, password: string): Promise<UserInfo> {
    const payload: RegisterPayload = {
      phone: UserApi.cleanPhone(phone),
      password: password
    };
    return HttpClient.post<UserInfo>('/user/register', payload);
  }
}

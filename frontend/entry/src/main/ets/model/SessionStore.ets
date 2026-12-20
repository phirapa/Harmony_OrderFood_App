import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { UserInfo } from './Dto';

const PREF_NAME: string = 'user_session';
const KEY_USER: string = 'current_user';

// 全局登录会话：内存状态 + Preferences 持久化
@ObservedV2
export class SessionStore {
  @Trace user: UserInfo | null = null;

  // 启动时从本地恢复登录状态，返回恢复到的用户
  async restore(context: common.UIAbilityContext): Promise<UserInfo | null> {
    try {
      const prefs: preferences.Preferences = await preferences.getPreferences(context, PREF_NAME);
      const raw: string = await prefs.get(KEY_USER, '') as string;
      if (raw.length === 0) {
        this.user = null;
        return null;
      }
      const saved: UserInfo = JSON.parse(raw) as UserInfo;
      this.user = saved;
      return saved;
    } catch (err) {
      this.user = null;
      return null;
    }
  }

  // 登录/注册成功后保存会话
  async save(context: common.UIAbilityContext, user: UserInfo): Promise<void> {
    this.user = user;
    try {
      const prefs: preferences.Preferences = await preferences.getPreferences(context, PREF_NAME);
      await prefs.put(KEY_USER, JSON.stringify(user));
      await prefs.flush();
    } catch (err) {
      // 持久化失败不影响本次登录
    }
  }

  // 退出登录时清理内存与本地缓存
  async clear(context: common.UIAbilityContext): Promise<void> {
    this.user = null;
    try {
      const prefs: preferences.Preferences = await preferences.getPreferences(context, PREF_NAME);
      await prefs.delete(KEY_USER);
      await prefs.flush();
    } catch (err) {
      // 清理失败时忽略
    }
  }
}

export const sessionStore: SessionStore = new SessionStore();

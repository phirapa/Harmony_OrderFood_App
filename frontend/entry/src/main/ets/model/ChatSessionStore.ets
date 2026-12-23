import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

const PREF_NAME: string = 'ai_chat_session';
const KEY_PREFIX: string = 'session_id_';

// AI 对话会话 ID 持久化：按登录用户分别保存，关闭 App 后再次进入继续使用同一会话
export class ChatSessionStore {
  private static buildKey(owner: string): string {
    return KEY_PREFIX + (owner.length > 0 ? owner : 'guest');
  }

  // 读取已有会话 ID，没有则生成并保存
  static async loadOrCreate(context: common.UIAbilityContext, owner: string): Promise<string> {
    const key: string = ChatSessionStore.buildKey(owner);
    try {
      const prefs: preferences.Preferences = await preferences.getPreferences(context, PREF_NAME);
      const saved: string = await prefs.get(key, '') as string;
      if (saved.length > 0) {
        return saved;
      }
      const created: string = 'session-' + Date.now().toString() + '-' +
        Math.floor(Math.random() * 1000000).toString();
      await prefs.put(key, created);
      await prefs.flush();
      return created;
    } catch (err) {
      // 持久化失败时降级为本次进程内会话，不阻塞聊天
      return 'session-' + Date.now().toString() + '-' +
        Math.floor(Math.random() * 1000000).toString();
    }
  }
}

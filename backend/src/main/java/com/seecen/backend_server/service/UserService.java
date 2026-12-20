package com.seecen.backend_server.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.seecen.backend_server.entity.User;

/**
 * 继承 mp 框架的 IService 接口，无需手动定义基本的crud方法
 */
public interface UserService extends IService<User> {

    // 根据手机号查询用户，不存在返回 null
    User findByPhone(String phone);

    // 注册新用户
    User register(String phone, String password, String username);
}

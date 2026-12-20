package com.seecen.backend_server.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.seecen.backend_server.entity.User;
import com.seecen.backend_server.mapper.UserMapper;
import com.seecen.backend_server.service.UserService;
import org.springframework.stereotype.Service;

/**
 * User 的业务实现类
 */
@Service
public class UserServiceImpl extends ServiceImpl<UserMapper, User> implements UserService {

    /**
     * 根据手机号查询用户
     */
    @Override
    public User findByPhone(String phone) {
        LambdaQueryWrapper<User> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(User::getPhone, phone);
        return this.getOne(wrapper);
    }

    /**
     * 注册新用户：登录与注册分离后，注册只负责新增用户
     */
    @Override
    public User register(String phone, String password, String username) {
        User newUser = new User();
        newUser.setPhone(phone);
        newUser.setUsername(username);
        newUser.setPassword(password);
        newUser.setCardNumber("");
        newUser.setAvatar("avatar/avatar04.png");
        this.save(newUser);
        return newUser;
    }
}

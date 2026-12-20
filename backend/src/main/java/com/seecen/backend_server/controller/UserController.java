package com.seecen.backend_server.controller;

import com.seecen.backend_server.dto.LoginRequest;
import com.seecen.backend_server.dto.RegisterRequest;
import com.seecen.backend_server.entity.User;
import com.seecen.backend_server.result.Result;
import com.seecen.backend_server.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

@RestController  // restful 风格的响应
@CrossOrigin     // 解决跨域
@RequestMapping("/user")   // 请求一级映射
public class UserController {

    @Autowired
    private UserService userService;

    /**
     * 登录接口：手机号不存在时直接返回失败，不再自动注册
     */
    @PostMapping("/login")
    public Result<User> login(@RequestBody LoginRequest request) {
        String phone = request.getPhone() == null ? "" : request.getPhone().trim();
        if (phone.isEmpty()) {
            return Result.error("请输入手机号");
        }

        User user = userService.findByPhone(phone);
        if (user == null) {
            return Result.error("用户不存在，请先注册");
        }

        // 密码登录时校验密码；验证码登录暂不校验验证码
        String password = request.getPassword();
        if (password != null && !password.isEmpty() && !password.equals(user.getPassword())) {
            return Result.error("密码错误");
        }

        return Result.success("登录成功！", user);
    }

    /**
     * 根据手机号查询用户（不存在返回失败）
     */
    @GetMapping("/{phone}")
    public Result<User> phoneLogin(@PathVariable String phone) {
        User user = userService.findByPhone(phone);
        if (user == null) {
            return Result.error("用户不存在，请先注册");
        }
        return Result.success("登录成功！", user);
    }

    /**
     * 注册接口：校验手机号是否已注册，并保存用户设置的密码
     */
    @PostMapping("/register")
    public Result<User> register(@RequestBody RegisterRequest request) {
        String phone = request.getPhone() == null ? "" : request.getPhone().trim();
        String password = request.getPassword() == null ? "" : request.getPassword();

        if (phone.isEmpty()) {
            return Result.error("请输入手机号");
        }
        if (!phone.matches("^1\\d{10}$")) {
            return Result.error("手机号格式不正确");
        }
        if (password.length() < 6 || password.length() > 20) {
            return Result.error("密码长度需为 6-20 位");
        }
        if (userService.findByPhone(phone) != null) {
            return Result.error("该手机号已注册，请直接登录");
        }

        User user = userService.register(phone, password, "一颗小虎牙");
        return Result.success("注册成功", user);
    }

    // 测试方法
    @RequestMapping("/hello")
    public Result<User> hello() {
        User user = new User();
        user.setId(123);
        user.setUsername("tom");
        user.setPhone("13500001234");

        return Result.success("查询用户成功", user);
    }
}

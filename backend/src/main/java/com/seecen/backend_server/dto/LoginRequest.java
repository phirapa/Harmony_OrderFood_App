package com.seecen.backend_server.dto;

import lombok.Data;

/**
 * 登录请求参数
 */
@Data
public class LoginRequest {

    private String phone;

    // 密码登录时传入密码；验证码登录时可为空
    private String password;
}

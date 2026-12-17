package io.github.igorluna06.mergementor;

import org.springframework.boot.SpringApplication;

public class TestMergementorApplication {

	public static void main(String[] args) {
		SpringApplication.from(MergementorApplication::main).with(TestcontainersConfiguration.class).run(args);
	}

}

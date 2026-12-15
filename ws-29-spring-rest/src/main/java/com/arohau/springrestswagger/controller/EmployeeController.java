package com.arohau.springrestswagger.controller;

import com.arohau.springrestswagger.entity.Employee;
import com.arohau.springrestswagger.service.EmployeeService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("employees")
public class EmployeeController {

    @Autowired
    private EmployeeService employeeService;

    // Aggregate root
    // tag::get-aggregate-root[]
    @GetMapping
    public List<Employee> all() {
        return employeeService.getAll();
    }
    
    // Examples: /employees?page=0&size=2
    //           /employees?page=0&size=2&sort=firstName,asc
    //           /employees?page=0&size=2&sort=firstName,lastName,asc
    @GetMapping
    public Page<Employee> all(Pageable pageable) {
        return employeeService.getPageable(pageable);
    }

    // Example: /employees/sorted?sort=lastName,desc
    @GetMapping("/sorted")
    public List<Employee> sorted(Sort sort) {
        return employeeService.getSorted(sort);
    }

    // Single item
    @GetMapping("/{id}")
    public Employee one(@PathVariable Long id) {
        return employeeService.getById(id);
    }

    @PostMapping
    public Employee newEmployee(@RequestBody Employee newEmployee) {
        return employeeService.saveNewEmployee(newEmployee);
    }

    @PutMapping("/{id}")
    public Employee replaceEmployee(@RequestBody Employee newEmployee, @PathVariable Long id) {
        return employeeService.updateById(id, newEmployee);
    }

    @DeleteMapping("/{id}")
    public void deleteEmployee(@PathVariable Long id) {
        employeeService.deleteById(id);
    }

    @DeleteMapping("/name/{firstName}")
    public void deleteEmployee(@PathVariable String firstName) {
        employeeService.deleteByFirstName(firstName);
    }
}
